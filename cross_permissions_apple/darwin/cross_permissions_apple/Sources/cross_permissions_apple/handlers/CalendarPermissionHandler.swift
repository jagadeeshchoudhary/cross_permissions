import EventKit

/// The type of calendar access to request.
enum CalendarAccessType {
    case full
    case writeOnly
}

/// Handles calendar permission on iOS and macOS using EventKit.
///
/// Supports full read-write access and write-only access (iOS 17+/macOS 14+).
class CalendarPermissionHandler: PermissionHandler {
    let permission: String
    let accessType: CalendarAccessType

    init(permission: String, accessType: CalendarAccessType) {
        self.permission = permission
        self.accessType = accessType
    }

    var isSupported: Bool { true }

    func checkStatus() async -> String {
        let status = EKEventStore.authorizationStatus(for: .event)
        return mapStatus(status)
    }

    func request() async -> String {
        let currentStatus = EKEventStore.authorizationStatus(for: .event)
        guard currentStatus == .notDetermined else {
            return mapStatus(currentStatus)
        }

        let store = EKEventStore()
        do {
            var granted: Bool
            if #available(iOS 17.0, macOS 14.0, *) {
                switch accessType {
                case .full:
                    granted = try await store.requestFullAccessToEvents()
                case .writeOnly:
                    granted = try await store.requestWriteOnlyAccessToEvents()
                }
            } else {
                // Legacy API (pre-iOS 17)
                granted = try await store.requestAccess(to: .event)
            }
            return granted
                ? PermissionStatusMapper.granted
                : PermissionStatusMapper.permanentlyDenied
        } catch {
            return PermissionStatusMapper.permanentlyDenied
        }
    }

    private func mapStatus(_ status: EKAuthorizationStatus) -> String {
        switch status {
        case .notDetermined:
            return PermissionStatusMapper.notDetermined
        case .restricted:
            return PermissionStatusMapper.restricted
        case .denied:
            return PermissionStatusMapper.permanentlyDenied
        case .authorized:
            return PermissionStatusMapper.granted
        #if compiler(>=5.9)
        case .fullAccess:
            return PermissionStatusMapper.granted
        case .writeOnly:
            // Write-only access granted
            return accessType == .writeOnly
                ? PermissionStatusMapper.granted
                : PermissionStatusMapper.limited
        #endif
        @unknown default:
            return PermissionStatusMapper.notDetermined
        }
    }
}

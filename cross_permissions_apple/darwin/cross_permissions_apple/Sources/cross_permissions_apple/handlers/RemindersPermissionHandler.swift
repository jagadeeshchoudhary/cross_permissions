import EventKit

/// Handles reminders permission on iOS and macOS using EventKit.
class RemindersPermissionHandler: PermissionHandler {
    let permission = "reminders"

    var isSupported: Bool { true }

    func checkStatus() async -> String {
        let status = EKEventStore.authorizationStatus(for: .reminder)
        return mapStatus(status)
    }

    func request() async -> String {
        let currentStatus = EKEventStore.authorizationStatus(for: .reminder)
        guard currentStatus == .notDetermined else {
            return mapStatus(currentStatus)
        }

        let store = EKEventStore()
        do {
            var granted: Bool
            if #available(iOS 17.0, macOS 14.0, *) {
                granted = try await store.requestFullAccessToReminders()
            } else {
                granted = try await store.requestAccess(to: .reminder)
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
            return PermissionStatusMapper.limited
        #endif
        @unknown default:
            return PermissionStatusMapper.notDetermined
        }
    }
}

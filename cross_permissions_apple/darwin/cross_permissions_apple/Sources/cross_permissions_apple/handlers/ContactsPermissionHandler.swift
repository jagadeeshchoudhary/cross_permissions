import Contacts

/// Handles contacts permission on iOS and macOS.
///
/// Apple does not distinguish between read-only and write-only contacts access,
/// so all contacts variants ("contacts", "contactsReadOnly", "contactsWriteOnly")
/// check and request the same underlying permission.
class ContactsPermissionHandler: PermissionHandler {
    let permission: String

    init(permission: String) {
        self.permission = permission
    }

    var isSupported: Bool { true }

    func checkStatus() async -> String {
        let status = CNContactStore.authorizationStatus(for: .contacts)
        return mapStatus(status)
    }

    func request() async -> String {
        let currentStatus = CNContactStore.authorizationStatus(for: .contacts)
        guard currentStatus == .notDetermined else {
            return mapStatus(currentStatus)
        }

        let store = CNContactStore()
        do {
            let granted = try await store.requestAccess(for: .contacts)
            return granted
                ? PermissionStatusMapper.granted
                : PermissionStatusMapper.permanentlyDenied
        } catch {
            return PermissionStatusMapper.permanentlyDenied
        }
    }

    private func mapStatus(_ status: CNAuthorizationStatus) -> String {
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
        case .limited:
            return PermissionStatusMapper.limited
        #endif
        @unknown default:
            return PermissionStatusMapper.notDetermined
        }
    }
}

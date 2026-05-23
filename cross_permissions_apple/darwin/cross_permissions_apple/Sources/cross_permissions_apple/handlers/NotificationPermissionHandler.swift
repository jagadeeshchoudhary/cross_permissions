import UserNotifications

/// Handles notification permission on iOS and macOS.
///
/// Supports detection of `.provisional` (quiet) notification status.
class NotificationPermissionHandler: PermissionHandler {
    let permission = "notification"

    var isSupported: Bool { true }

    func checkStatus() async -> String {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return mapStatus(settings.authorizationStatus)
    }

    func request() async -> String {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        guard settings.authorizationStatus == .notDetermined else {
            return mapStatus(settings.authorizationStatus)
        }

        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            return granted
                ? PermissionStatusMapper.granted
                : PermissionStatusMapper.permanentlyDenied
        } catch {
            return PermissionStatusMapper.permanentlyDenied
        }
    }

    private func mapStatus(_ status: UNAuthorizationStatus) -> String {
        switch status {
        case .notDetermined:
            return PermissionStatusMapper.notDetermined
        case .denied:
            return PermissionStatusMapper.permanentlyDenied
        case .authorized:
            return PermissionStatusMapper.granted
        case .provisional:
            return PermissionStatusMapper.provisional
        case .ephemeral:
            // Ephemeral (App Clips) — treat as provisional.
            return PermissionStatusMapper.provisional
        @unknown default:
            return PermissionStatusMapper.notDetermined
        }
    }
}

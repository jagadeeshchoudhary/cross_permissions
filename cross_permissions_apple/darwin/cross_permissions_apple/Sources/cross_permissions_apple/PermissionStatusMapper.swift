import AVFoundation

/// Maps native Apple authorization statuses to the string values expected by Dart.
///
/// On Apple platforms, a "denied" status is effectively permanent because
/// the system will not re-show the permission prompt once denied. Therefore,
/// `.denied` maps to `"permanentlyDenied"` rather than `"denied"`.
enum PermissionStatusMapper {
    // MARK: - Status String Constants

    static let granted = "granted"
    static let permanentlyDenied = "permanentlyDenied"
    static let restricted = "restricted"
    static let notDetermined = "notDetermined"
    static let limited = "limited"
    static let provisional = "provisional"

    // MARK: - AVFoundation Mapping

    /// Maps AVFoundation authorization status (Camera, Microphone) to a
    /// Dart-compatible status string.
    static func mapAVAuthorizationStatus(_ status: AVAuthorizationStatus) -> String {
        switch status {
        case .notDetermined:
            return notDetermined
        case .restricted:
            return restricted
        case .denied:
            return permanentlyDenied
        case .authorized:
            return granted
        @unknown default:
            return notDetermined
        }
    }
}

#if os(iOS)
import Speech

/// Handles speech recognition permission on iOS.
///
/// Speech recognition is not available on macOS, so this handler is
/// conditionally compiled for iOS only.
class SpeechPermissionHandler: PermissionHandler {
    let permission = "speech"

    var isSupported: Bool { true }

    func checkStatus() async -> String {
        let status = SFSpeechRecognizer.authorizationStatus()
        return mapStatus(status)
    }

    func request() async -> String {
        let currentStatus = SFSpeechRecognizer.authorizationStatus()
        guard currentStatus == .notDetermined else {
            return mapStatus(currentStatus)
        }

        return await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: self.mapStatus(status))
            }
        }
    }

    private func mapStatus(_ status: SFSpeechRecognizerAuthorizationStatus) -> String {
        switch status {
        case .notDetermined:
            return PermissionStatusMapper.notDetermined
        case .denied:
            return PermissionStatusMapper.permanentlyDenied
        case .restricted:
            return PermissionStatusMapper.restricted
        case .authorized:
            return PermissionStatusMapper.granted
        @unknown default:
            return PermissionStatusMapper.notDetermined
        }
    }
}
#endif

import AVFoundation

/// Handles microphone permission on iOS and macOS using AVFoundation.
class MicrophonePermissionHandler: PermissionHandler {
    let permission = "microphone"

    var isSupported: Bool { true }

    func checkStatus() async -> String {
        let status = AVCaptureDevice.authorizationStatus(for: .audio)
        return PermissionStatusMapper.mapAVAuthorizationStatus(status)
    }

    func request() async -> String {
        let currentStatus = AVCaptureDevice.authorizationStatus(for: .audio)
        guard currentStatus == .notDetermined else {
            return PermissionStatusMapper.mapAVAuthorizationStatus(currentStatus)
        }

        let granted = await AVCaptureDevice.requestAccess(for: .audio)
        return granted
            ? PermissionStatusMapper.granted
            : PermissionStatusMapper.permanentlyDenied
    }
}

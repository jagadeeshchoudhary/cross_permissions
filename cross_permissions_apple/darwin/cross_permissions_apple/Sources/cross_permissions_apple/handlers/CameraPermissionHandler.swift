import AVFoundation

/// Handles camera permission on iOS and macOS using AVFoundation.
class CameraPermissionHandler: PermissionHandler {
    let permission = "camera"

    var isSupported: Bool { true }

    func checkStatus() async -> String {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        return PermissionStatusMapper.mapAVAuthorizationStatus(status)
    }

    func request() async -> String {
        let currentStatus = AVCaptureDevice.authorizationStatus(for: .video)
        guard currentStatus == .notDetermined else {
            return PermissionStatusMapper.mapAVAuthorizationStatus(currentStatus)
        }

        let granted = await AVCaptureDevice.requestAccess(for: .video)
        return granted
            ? PermissionStatusMapper.granted
            : PermissionStatusMapper.permanentlyDenied
    }
}

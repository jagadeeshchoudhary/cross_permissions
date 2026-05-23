import Photos

/// Handles photo library permission on iOS and macOS.
///
/// Supports both full read-write access and add-only access,
/// as well as detecting iOS 14+ limited photo access.
class PhotosPermissionHandler: PermissionHandler {
    let permission: String
    let accessLevel: PHAccessLevel

    /// - Parameters:
    ///   - permission: The Dart permission name (e.g., "photos", "photosAddOnly").
    ///   - accessLevel: The PHAccessLevel to check/request.
    init(permission: String, accessLevel: PHAccessLevel) {
        self.permission = permission
        self.accessLevel = accessLevel
    }

    var isSupported: Bool { true }

    func checkStatus() async -> String {
        let status = PHPhotoLibrary.authorizationStatus(for: accessLevel)
        return mapStatus(status)
    }

    func request() async -> String {
        let currentStatus = PHPhotoLibrary.authorizationStatus(for: accessLevel)
        guard currentStatus == .notDetermined else {
            return mapStatus(currentStatus)
        }

        let newStatus = await PHPhotoLibrary.requestAuthorization(for: accessLevel)
        return mapStatus(newStatus)
    }

    private func mapStatus(_ status: PHAuthorizationStatus) -> String {
        switch status {
        case .notDetermined:
            return PermissionStatusMapper.notDetermined
        case .restricted:
            return PermissionStatusMapper.restricted
        case .denied:
            // iOS: once denied, system never re-asks → permanentlyDenied
            return PermissionStatusMapper.permanentlyDenied
        case .authorized:
            return PermissionStatusMapper.granted
        case .limited:
            return PermissionStatusMapper.limited
        @unknown default:
            return PermissionStatusMapper.notDetermined
        }
    }
}

#if os(iOS)
import AppTrackingTransparency

/// Handles App Tracking Transparency permission on iOS 14+.
///
/// This permission is iOS-only and controls whether the app can access
/// the device's advertising identifier (IDFA).
class TrackingPermissionHandler: PermissionHandler {
    let permission = "appTrackingTransparency"

    var isSupported: Bool {
        if #available(iOS 14.0, *) {
            return true
        }
        return false
    }

    func checkStatus() async -> String {
        if #available(iOS 14.0, *) {
            let status = ATTrackingManager.trackingAuthorizationStatus
            return mapStatus(status)
        }
        // Pre-iOS 14: tracking was allowed by default.
        return PermissionStatusMapper.granted
    }

    func request() async -> String {
        if #available(iOS 14.0, *) {
            let currentStatus = ATTrackingManager.trackingAuthorizationStatus
            guard currentStatus == .notDetermined else {
                return mapStatus(currentStatus)
            }

            let status = await ATTrackingManager.requestTrackingAuthorization()
            return mapStatus(status)
        }
        return PermissionStatusMapper.granted
    }

    @available(iOS 14.0, *)
    private func mapStatus(_ status: ATTrackingManager.AuthorizationStatus) -> String {
        switch status {
        case .notDetermined:
            return PermissionStatusMapper.notDetermined
        case .restricted:
            return PermissionStatusMapper.restricted
        case .denied:
            return PermissionStatusMapper.permanentlyDenied
        case .authorized:
            return PermissionStatusMapper.granted
        @unknown default:
            return PermissionStatusMapper.notDetermined
        }
    }
}
#endif

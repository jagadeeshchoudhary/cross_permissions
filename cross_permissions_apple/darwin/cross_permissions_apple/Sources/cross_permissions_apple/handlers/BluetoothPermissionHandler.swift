import CoreBluetooth

/// Handles Bluetooth permission on iOS and macOS using CoreBluetooth.
///
/// Note: Bluetooth authorization is triggered automatically when a
/// `CBCentralManager` is first initialized. Checking status does not prompt.
class BluetoothPermissionHandler: PermissionHandler {
    let permission = "bluetooth"

    var isSupported: Bool { true }

    func checkStatus() async -> String {
        let authorization = CBCentralManager.authorization
        return mapStatus(authorization)
    }

    func request() async -> String {
        let authorization = CBCentralManager.authorization
        guard authorization == .notDetermined else {
            return mapStatus(authorization)
        }

        // Creating a CBCentralManager triggers the system Bluetooth permission
        // dialog. We need to observe the state change via delegate.
        return await withCheckedContinuation { continuation in
            let delegate = BluetoothDelegate { status in
                continuation.resume(returning: status)
            }
            // Keep delegate alive during the request.
            _ = CBCentralManager(delegate: delegate, queue: nil)
        }
    }

    private func mapStatus(_ authorization: CBManagerAuthorization) -> String {
        switch authorization {
        case .notDetermined:
            return PermissionStatusMapper.notDetermined
        case .restricted:
            return PermissionStatusMapper.restricted
        case .denied:
            return PermissionStatusMapper.permanentlyDenied
        case .allowedAlways:
            return PermissionStatusMapper.granted
        @unknown default:
            return PermissionStatusMapper.notDetermined
        }
    }
}

/// Internal delegate to observe CBCentralManager state changes.
private class BluetoothDelegate: NSObject, CBCentralManagerDelegate {
    private let onStatusDetermined: (String) -> Void
    private var hasReported = false

    init(onStatusDetermined: @escaping (String) -> Void) {
        self.onStatusDetermined = onStatusDetermined
        super.init()
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        guard !hasReported else { return }
        hasReported = true

        let authorization = CBCentralManager.authorization
        let status: String
        switch authorization {
        case .allowedAlways:
            status = PermissionStatusMapper.granted
        case .denied:
            status = PermissionStatusMapper.permanentlyDenied
        case .restricted:
            status = PermissionStatusMapper.restricted
        default:
            status = PermissionStatusMapper.notDetermined
        }
        onStatusDetermined(status)
    }
}

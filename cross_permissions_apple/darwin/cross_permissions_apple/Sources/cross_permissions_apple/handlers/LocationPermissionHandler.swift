import CoreLocation

/// The type of location access to request.
enum LocationType {
    case whenInUse
    case always
}

/// Handles location permission on iOS and macOS using CoreLocation.
///
/// Supports:
/// - When In Use vs Always authorization
/// - Precise vs reduced accuracy detection (iOS 14+)
/// - Temporary precise location requests (iOS 14+)
class LocationPermissionHandler: NSObject, PermissionHandler, CLLocationManagerDelegate {
    let permission: String
    let locationType: LocationType

    private let locationManager = CLLocationManager()
    private var statusContinuation: CheckedContinuation<String, Never>?
    private var preciseLocationCompletion: ((String) -> Void)?

    init(permission: String, locationType: LocationType) {
        self.permission = permission
        self.locationType = locationType
        super.init()
        locationManager.delegate = self
    }

    var isSupported: Bool { true }

    func checkStatus() async -> String {
        let status = locationManager.authorizationStatus
        return mapStatus(status)
    }

    func request() async -> String {
        let currentStatus = locationManager.authorizationStatus
        guard currentStatus == .notDetermined else {
            return mapStatus(currentStatus)
        }

        return await withCheckedContinuation { continuation in
            self.statusContinuation = continuation
            switch locationType {
            case .whenInUse:
                locationManager.requestWhenInUseAuthorization()
            case .always:
                locationManager.requestAlwaysAuthorization()
            }
        }
    }

    /// Returns the current accuracy level as a string ("precise" or "reduced").
    func getAccuracy() -> String {
        if #available(iOS 14.0, macOS 11.0, *) {
            switch locationManager.accuracyAuthorization {
            case .fullAccuracy:
                return "precise"
            case .reducedAccuracy:
                return "reduced"
            @unknown default:
                return "precise"
            }
        }
        return "precise"
    }

    /// Requests temporary full-accuracy location access (iOS 14+).
    ///
    /// - Parameter purposeKey: Must match a key in
    ///   `NSLocationTemporaryUsageDescriptionDictionary` in Info.plist.
    func requestTemporaryPreciseLocation(purposeKey: String, completion: @escaping (String) -> Void) {
        #if os(iOS)
        if #available(iOS 14.0, *) {
            preciseLocationCompletion = completion
            locationManager.requestTemporaryFullAccuracyAuthorization(withPurposeKey: purposeKey) { [weak self] error in
                guard let self = self else { return }
                if error != nil {
                    completion(self.mapStatus(self.locationManager.authorizationStatus))
                } else {
                    let accuracy = self.getAccuracy()
                    let status = accuracy == "precise"
                        ? PermissionStatusMapper.granted
                        : self.mapStatus(self.locationManager.authorizationStatus)
                    completion(status)
                }
                self.preciseLocationCompletion = nil
            }
        } else {
            completion(mapStatus(locationManager.authorizationStatus))
        }
        #else
        // macOS doesn't support temporary precise location.
        completion(mapStatus(locationManager.authorizationStatus))
        #endif
    }

    // MARK: - CLLocationManagerDelegate

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = mapStatus(manager.authorizationStatus)
        if let continuation = statusContinuation {
            statusContinuation = nil
            continuation.resume(returning: status)
        }
    }

    // MARK: - Private

    private func mapStatus(_ status: CLAuthorizationStatus) -> String {
        switch status {
        case .notDetermined:
            return PermissionStatusMapper.notDetermined
        case .restricted:
            return PermissionStatusMapper.restricted
        case .denied:
            return PermissionStatusMapper.permanentlyDenied
        case .authorizedAlways:
            return PermissionStatusMapper.granted
        #if os(iOS)
        case .authorizedWhenInUse:
            if locationType == .always {
                // User granted "when in use" but we requested "always."
                // Treat this as granted since at least partial access is available.
                return PermissionStatusMapper.granted
            }
            return PermissionStatusMapper.granted
        #endif
        #if os(macOS)
        case .authorized:
            return PermissionStatusMapper.granted
        #endif
        @unknown default:
            return PermissionStatusMapper.notDetermined
        }
    }
}

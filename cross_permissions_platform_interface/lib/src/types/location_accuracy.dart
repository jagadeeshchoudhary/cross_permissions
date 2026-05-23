/// The precision level for location access.
///
/// On iOS 14+, users can choose between precise and approximate location.
/// On Android, this maps to ACCESS_FINE_LOCATION vs ACCESS_COARSE_LOCATION.
enum LocationAccuracy {
  /// Approximate location (~3km radius on iOS, coarse on Android).
  reduced,

  /// Precise GPS coordinates.
  precise,
}

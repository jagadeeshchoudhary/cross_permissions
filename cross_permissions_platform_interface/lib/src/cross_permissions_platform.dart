import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'types/location_accuracy.dart';
import 'types/permission.dart';
import 'types/permission_status.dart';

/// The interface that all platform-specific implementations must implement.
///
/// Platform implementations should extend this class rather than implement it,
/// as it uses [PlatformInterface] token verification.
abstract class CrossPermissionsPlatform extends PlatformInterface {
  /// Constructs a [CrossPermissionsPlatform].
  CrossPermissionsPlatform() : super(token: _token);

  static final Object _token = Object();

  static CrossPermissionsPlatform _instance = _DefaultCrossPermissionsPlatform();

  /// The current platform implementation.
  ///
  /// Set by platform-specific implementations via their `registerWith()` method.
  static CrossPermissionsPlatform get instance => _instance;

  /// Sets the platform implementation.
  ///
  /// Platform implementations call this in their `registerWith()`.
  static set instance(CrossPermissionsPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  // ── Core Permission Methods ────────────────────────────────────────────

  /// Checks the current status of [permission] without triggering a request.
  Future<PermissionStatus> checkPermission(Permission permission);

  /// Requests [permission] from the user.
  ///
  /// Returns the resulting [PermissionStatus] after the user responds.
  /// If the permission was already granted, returns [PermissionStatus.granted].
  /// If the permission is not supported on this platform, implementations
  /// should return [PermissionStatus.granted] or throw an [UnsupportedError].
  Future<PermissionStatus> requestPermission(Permission permission);

  /// Requests multiple [permissions] at once.
  ///
  /// Returns a map of each [Permission] to its resulting [PermissionStatus].
  /// Platforms that support batch requests (Android) will show a single dialog.
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  );

  // ── Settings ───────────────────────────────────────────────────────────

  /// Opens the platform's app settings page.
  ///
  /// Returns `true` if the settings page was successfully opened.
  Future<bool> openSettings();

  // ── Status Stream ──────────────────────────────────────────────────────

  /// Returns a stream that emits [PermissionStatus] changes for [permission].
  ///
  /// Not all platforms or permissions support real-time status updates.
  /// Unsupported combinations may return an empty stream or throw.
  Stream<PermissionStatus> permissionStatusStream(Permission permission);

  // ── Rationale Support ──────────────────────────────────────────────────

  /// Whether the platform recommends showing a rationale to the user before
  /// requesting [permission].
  ///
  /// - **Android**: Returns `true` if `shouldShowRequestPermissionRationale()`
  ///   returns true (user denied once but didn't check "Don't ask again").
  /// - **Other platforms**: Returns `false`.
  Future<bool> shouldShowRationale(Permission permission);

  // ── Location Accuracy ──────────────────────────────────────────────────

  /// Gets the current location accuracy level.
  ///
  /// - **iOS 14+**: Returns whether the user chose precise or approximate.
  /// - **Android**: Returns [LocationAccuracy.precise] if ACCESS_FINE_LOCATION
  ///   is granted, [LocationAccuracy.reduced] if only ACCESS_COARSE_LOCATION.
  /// - **Other**: Returns [LocationAccuracy.precise] by default.
  Future<LocationAccuracy> getLocationAccuracy();

  /// Requests temporary precise location access (iOS 14+ only).
  ///
  /// [purposeKey] must match a key in the app's
  /// `NSLocationTemporaryUsageDescriptionDictionary` Info.plist entry.
  ///
  /// On non-iOS platforms, returns the current location permission status.
  Future<PermissionStatus> requestTemporaryPreciseLocation({
    required String purposeKey,
  });
}

/// Default implementation that throws [UnimplementedError] for all methods.
///
/// This ensures that if no platform implementation registers itself, callers
/// get helpful error messages instead of silent failures.
class _DefaultCrossPermissionsPlatform extends CrossPermissionsPlatform {
  @override
  Future<PermissionStatus> checkPermission(Permission permission) {
    throw UnimplementedError(
      'checkPermission() has not been implemented for this platform. '
      'Make sure the platform-specific cross_permissions package is included '
      'in your pubspec.yaml.',
    );
  }

  @override
  Future<PermissionStatus> requestPermission(Permission permission) {
    throw UnimplementedError(
      'requestPermission() has not been implemented for this platform.',
    );
  }

  @override
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) {
    throw UnimplementedError(
      'requestPermissions() has not been implemented for this platform.',
    );
  }

  @override
  Future<bool> openSettings() {
    throw UnimplementedError(
      'openSettings() has not been implemented for this platform.',
    );
  }

  @override
  Stream<PermissionStatus> permissionStatusStream(Permission permission) {
    throw UnimplementedError(
      'permissionStatusStream() has not been implemented for this platform.',
    );
  }

  @override
  Future<bool> shouldShowRationale(Permission permission) {
    throw UnimplementedError(
      'shouldShowRationale() has not been implemented for this platform.',
    );
  }

  @override
  Future<LocationAccuracy> getLocationAccuracy() {
    throw UnimplementedError(
      'getLocationAccuracy() has not been implemented for this platform.',
    );
  }

  @override
  Future<PermissionStatus> requestTemporaryPreciseLocation({
    required String purposeKey,
  }) {
    throw UnimplementedError(
      'requestTemporaryPreciseLocation() has not been implemented for this platform.',
    );
  }
}

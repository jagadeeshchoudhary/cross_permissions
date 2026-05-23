/// Web implementation of the cross_permissions plugin.
///
/// Uses the browser Permissions API (`navigator.permissions.query()`) and
/// real triggering APIs (`getUserMedia`, `getCurrentPosition`,
/// `Notification.requestPermission()`) to manage permissions on the web.
///
/// Fully WASM-compatible — uses `package:web` and `dart:js_interop` instead
/// of the legacy `dart:html`.
library;

import 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';

import 'src/web_permission_handler.dart';
import 'src/web_permission_requester.dart';
import 'src/web_permission_stream.dart';

/// The web implementation of [CrossPermissionsPlatform].
///
/// This class is registered as the platform implementation via its
/// [registerWith] method, which is called automatically by the Flutter
/// framework during plugin registration.
class CrossPermissionsWeb extends CrossPermissionsPlatform {
  /// Registers this class as the default [CrossPermissionsPlatform] instance.
  ///
  /// Called automatically by the Flutter web plugin registrant.
  static void registerWith(Registrar registrar) {
    CrossPermissionsPlatform.instance = CrossPermissionsWeb();
  }

  // ── Core Permission Methods ──────────────────────────────────────────

  @override
  Future<PermissionStatus> checkPermission(Permission permission) {
    return WebPermissionHandler.checkPermission(permission);
  }

  @override
  Future<PermissionStatus> requestPermission(Permission permission) {
    return WebPermissionRequester.requestPermission(permission);
  }

  @override
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) async {
    final results = <Permission, PermissionStatus>{};
    // Web doesn't support batch permission requests. Request each
    // permission sequentially to avoid overwhelming the user with
    // multiple simultaneous browser prompts.
    for (final permission in permissions) {
      results[permission] = await requestPermission(permission);
    }
    return results;
  }

  // ── Settings ─────────────────────────────────────────────────────────

  @override
  Future<bool> openSettings() async {
    // Web browsers do not allow programmatic access to site permission
    // settings. The user must manually navigate to their browser's site
    // settings (e.g., clicking the lock icon in the address bar).
    return false;
  }

  // ── Status Stream ────────────────────────────────────────────────────

  @override
  Stream<PermissionStatus> permissionStatusStream(Permission permission) {
    return WebPermissionStream.statusStream(permission);
  }

  // ── Rationale Support ────────────────────────────────────────────────

  @override
  Future<bool> shouldShowRationale(Permission permission) async {
    // The concept of "should show rationale" is Android-specific.
    // On the web, the browser manages permission prompts entirely, so
    // there is no mechanism to detect whether a rationale should be shown.
    return false;
  }

  // ── Location Accuracy ────────────────────────────────────────────────

  @override
  Future<LocationAccuracy> getLocationAccuracy() async {
    // Web browsers do not expose a distinction between precise and
    // reduced location accuracy. The Geolocation API always returns the
    // best available accuracy, so we report precise.
    return LocationAccuracy.precise;
  }

  @override
  Future<PermissionStatus> requestTemporaryPreciseLocation({
    required String purposeKey,
  }) async {
    // Temporary precise location is an iOS 14+ concept. On the web,
    // location is always precise when granted, so we return the current
    // location permission status.
    return checkPermission(Permission.location);
  }
}

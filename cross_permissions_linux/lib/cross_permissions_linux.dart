/// Linux implementation of the cross_permissions plugin.
///
/// Uses D-Bus and XDG Desktop Portals for permission management in
/// sandboxed environments (Flatpak, Snap). Non-sandboxed Linux desktop
/// apps generally have unrestricted access to system resources.
library;

import 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart';
import 'package:flutter/foundation.dart';

import 'src/linux_permission_handler.dart';
import 'src/linux_settings_opener.dart';

/// The Linux implementation of [CrossPermissionsPlatform].
///
/// This class is registered as the platform implementation via the
/// `dartPluginClass` mechanism in `pubspec.yaml`. The Flutter engine calls
/// [registerWith] automatically.
class CrossPermissionsLinux extends CrossPermissionsPlatform {
  /// Creates a new [CrossPermissionsLinux] instance.
  CrossPermissionsLinux()
      : _handler = LinuxPermissionHandler();

  final LinuxPermissionHandler _handler;

  /// Registers this class as the default instance of
  /// [CrossPermissionsPlatform].
  static void registerWith() {
    CrossPermissionsPlatform.instance = CrossPermissionsLinux();
  }

  @override
  Future<PermissionStatus> checkPermission(Permission permission) {
    return _handler.checkPermission(permission);
  }

  @override
  Future<PermissionStatus> requestPermission(Permission permission) {
    return _handler.requestPermission(permission);
  }

  @override
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) {
    return _handler.requestPermissions(permissions);
  }

  @override
  Future<bool> openSettings() {
    return LinuxSettingsOpener.openSettings();
  }

  @override
  Stream<PermissionStatus> permissionStatusStream(Permission permission) {
    debugPrint(
      'cross_permissions_linux: permissionStatusStream() is not supported '
      'on Linux. Returning an empty stream for ${permission.name}.',
    );
    return const Stream<PermissionStatus>.empty();
  }

  @override
  Future<bool> shouldShowRationale(Permission permission) {
    return _handler.shouldShowRationale(permission);
  }

  @override
  Future<LocationAccuracy> getLocationAccuracy() {
    return _handler.getLocationAccuracy();
  }

  @override
  Future<PermissionStatus> requestTemporaryPreciseLocation({
    required String purposeKey,
  }) {
    return _handler.requestTemporaryPreciseLocation(purposeKey: purposeKey);
  }
}

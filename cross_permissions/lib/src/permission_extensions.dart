import 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart';

import 'cross_permissions.dart';

/// Convenience extensions on [Permission] for an ergonomic API.
///
/// Instead of:
/// ```dart
/// await CrossPermissions.check(Permission.camera);
/// ```
///
/// You can write:
/// ```dart
/// await Permission.camera.check();
/// ```
extension PermissionX on Permission {
  /// Checks the current status of this permission.
  Future<PermissionStatus> check() => CrossPermissions.check(this);

  /// Requests this permission from the user.
  Future<PermissionStatus> request() => CrossPermissions.request(this);

  /// Stream of status changes for this permission.
  Stream<PermissionStatus> get statusStream =>
      CrossPermissions.statusStream(this);

  /// Whether a rationale should be shown before requesting this permission.
  Future<bool> get shouldShowRationale =>
      CrossPermissions.shouldShowRationale(this);
}

/// Convenience extension for requesting multiple permissions at once.
///
/// ```dart
/// final results = await [Permission.camera, Permission.microphone].request();
/// ```
extension PermissionListX on List<Permission> {
  /// Requests all permissions in this list at once.
  Future<Map<Permission, PermissionStatus>> request() =>
      CrossPermissions.requestMultiple(this);
}

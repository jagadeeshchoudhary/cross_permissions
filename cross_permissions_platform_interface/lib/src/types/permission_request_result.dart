import 'permission.dart';
import 'permission_status.dart';

/// Result of a single permission request, bundling the [Permission]
/// with the resulting [PermissionStatus].
class PermissionRequestResult {
  /// The permission that was requested.
  final Permission permission;

  /// The resulting status after the request.
  final PermissionStatus status;

  /// Creates a [PermissionRequestResult].
  const PermissionRequestResult({
    required this.permission,
    required this.status,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PermissionRequestResult &&
          runtimeType == other.runtimeType &&
          permission == other.permission &&
          status == other.status;

  @override
  int get hashCode => Object.hash(permission, status);

  @override
  String toString() =>
      'PermissionRequestResult(permission: $permission, status: $status)';
}

import 'types/permission.dart';
import 'types/permission_status.dart';

/// Helpers for serializing/deserializing permission types over MethodChannel.
///
/// All platform implementations should use these to ensure consistent
/// string encoding across Dart ↔ native boundaries.
class PermissionCodec {
  PermissionCodec._();

  /// Converts a [Permission] to its string representation for MethodChannel.
  static String encodePermission(Permission permission) => permission.name;

  /// Converts a string from MethodChannel back to a [Permission].
  ///
  /// Throws [ArgumentError] if the string doesn't match any permission.
  static Permission decodePermission(String value) {
    return Permission.values.firstWhere(
      (p) => p.name == value,
      orElse: () => throw ArgumentError(
        'Unknown permission: "$value". '
        'Valid values: ${Permission.values.map((p) => p.name).join(', ')}',
      ),
    );
  }

  /// Converts a [PermissionStatus] to its string representation.
  static String encodeStatus(PermissionStatus status) => status.name;

  /// Converts a string from MethodChannel back to a [PermissionStatus].
  ///
  /// Throws [ArgumentError] if the string doesn't match any status.
  static PermissionStatus decodeStatus(String value) {
    return PermissionStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => throw ArgumentError(
        'Unknown permission status: "$value". '
        'Valid values: ${PermissionStatus.values.map((s) => s.name).join(', ')}',
      ),
    );
  }

  /// Encodes a list of [Permission]s to a list of strings.
  static List<String> encodePermissions(List<Permission> permissions) =>
      permissions.map(encodePermission).toList();

  /// Decodes a map of permission string → status string to typed map.
  static Map<Permission, PermissionStatus> decodePermissionStatusMap(
    Map<String, String> raw,
  ) {
    return raw.map(
      (key, value) => MapEntry(decodePermission(key), decodeStatus(value)),
    );
  }
}

/// A cross-platform permissions plugin for Flutter.
///
/// Provides a unified API to check, request, and stream permission statuses
/// across Android, iOS, macOS, Windows, Linux, and Web.
///
/// ## Quick Start
///
/// ```dart
/// import 'package:cross_permissions/cross_permissions.dart';
///
/// // Check a permission
/// final status = await CrossPermissions.check(Permission.camera);
///
/// // Request a permission
/// final result = await CrossPermissions.request(Permission.camera);
///
/// // Request multiple permissions at once
/// final results = await CrossPermissions.requestMultiple([
///   Permission.camera,
///   Permission.microphone,
/// ]);
///
/// // Open app settings (for permanently denied)
/// if (result.isPermanentlyDenied) {
///   await CrossPermissions.openSettings();
/// }
///
/// // Stream status changes
/// CrossPermissions.statusStream(Permission.location).listen((status) {
///   print('Location permission changed: $status');
/// });
/// ```
///
/// ## Extension Syntax
///
/// You can also use the ergonomic extension syntax on [Permission]:
///
/// ```dart
/// final status = await Permission.camera.check();
/// final result = await Permission.camera.request();
/// ```
library;

export 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart'
    show
        CrossPermissionsPlatform,
        LocationAccuracy,
        Permission,
        PermissionCodec,
        PermissionRequestResult,
        PermissionStatus,
        PermissionStatusX;

export 'src/cross_permissions.dart';
export 'src/permission_extensions.dart';

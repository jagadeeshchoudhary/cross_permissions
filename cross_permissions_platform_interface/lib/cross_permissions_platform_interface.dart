/// The platform interface for the cross_permissions plugin.
///
/// This package defines the abstract [CrossPermissionsPlatform] contract,
/// all shared types ([Permission], [PermissionStatus], etc.), and codec
/// helpers used by platform-specific implementations.
library;

export 'src/cross_permissions_platform.dart';
export 'src/codec.dart';
export 'src/types/location_accuracy.dart';
export 'src/types/permission.dart';
export 'src/types/permission_request_result.dart';
export 'src/types/permission_status.dart';

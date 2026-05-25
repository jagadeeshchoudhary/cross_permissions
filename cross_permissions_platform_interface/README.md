# cross_permissions_platform_interface

A common platform interface for the [`cross_permissions`](https://pub.dev/packages/cross_permissions) plugin.

This package defines the abstract `CrossPermissionsPlatform` contract, shared types, and serialization helpers used by all platform-specific implementations.

## Exported Types

| Type | Description |
|---|---|
| `CrossPermissionsPlatform` | Abstract class that platform implementations must extend |
| `Permission` | Enum of 25 permission types (camera, location, contacts, etc.) |
| `PermissionStatus` | Enum representing the current status of a permission |
| `PermissionStatusX` | Convenience extensions on `PermissionStatus` (`.isGranted`, `.isDenied`, etc.) |
| `PermissionRequestResult` | Result type for batch permission requests |
| `LocationAccuracy` | Enum for location accuracy levels (precise / reduced) |
| `PermissionCodec` | Serialization helpers for encoding/decoding permission data across platform channels |

## Usage

**App developers** should not depend on this package directly. Use [`cross_permissions`](https://pub.dev/packages/cross_permissions) instead.

**Platform implementers** should extend `CrossPermissionsPlatform` with a platform-specific implementation:

```dart
import 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart';

class CrossPermissionsMyPlatform extends CrossPermissionsPlatform {
  static void registerWith() {
    CrossPermissionsPlatform.instance = CrossPermissionsMyPlatform();
  }

  @override
  Future<PermissionStatus> checkPermission(Permission permission) async {
    // Platform-specific implementation
  }

  // ... implement remaining abstract methods
}
```

## Issues

Report issues and feature requests on the [issue tracker](https://github.com/jagadeeshchoudhary/cross_permissions/issues).

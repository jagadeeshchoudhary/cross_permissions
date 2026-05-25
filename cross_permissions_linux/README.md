# cross_permissions_linux

The Linux implementation of [`cross_permissions`](https://github.com/jagadeeshchoudhary/cross_permissions).

## Usage

This package is [endorsed](https://dart.dev/tools/pub/dependencies#endorsed-packages) and will be automatically included when you depend on `cross_permissions`. There is no need to add this package to your `pubspec.yaml` directly.

**Users should depend on [`cross_permissions`](https://pub.dev/packages/cross_permissions) instead of this package.**

## Implementation Details

- **Pure Dart** implementation using the [`dbus`](https://pub.dev/packages/dbus) package.
- Supports **XDG Desktop Portals** for permission management in Flatpak/Snap sandboxed applications.
- Non-sandboxed applications will report permissions as granted, since Linux desktop apps typically have full access.

## Issues

Please file any issues or feature requests at the [issue tracker](https://github.com/jagadeeshchoudhary/cross_permissions/issues).

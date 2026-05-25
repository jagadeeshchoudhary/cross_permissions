# cross_permissions_android

The Android implementation of [`cross_permissions`](https://github.com/jagadeeshchoudhary/cross_permissions).

## Usage

This package is [endorsed](https://dart.dev/tools/pub/dependencies#endorsed-packages) and will be automatically included when you depend on `cross_permissions`. There is no need to add this package to your `pubspec.yaml` directly.

**Users should depend on [`cross_permissions`](https://pub.dev/packages/cross_permissions) instead of this package.**

## Implementation Details

- Written in **Kotlin** using the modern **Activity Result APIs** for permission requests.
- Requires your `MainActivity` to extend `FlutterFragmentActivity` (instead of `FlutterActivity`) for proper Activity Result API support.

## Setup

In your app's `android/app/src/main/kotlin/.../MainActivity.kt`, ensure:

```kotlin
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity()
```

## Issues

Please file any issues or feature requests at the [issue tracker](https://github.com/jagadeeshchoudhary/cross_permissions/issues).

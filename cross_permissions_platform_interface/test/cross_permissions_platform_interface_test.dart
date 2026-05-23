import 'package:flutter_test/flutter_test.dart';
import 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart';

void main() {
  group('PermissionStatus', () {
    test('isGranted returns true for granted and limited', () {
      expect(PermissionStatus.granted.isGranted, isTrue);
      expect(PermissionStatus.limited.isGranted, isTrue);
      expect(PermissionStatus.denied.isGranted, isFalse);
      expect(PermissionStatus.permanentlyDenied.isGranted, isFalse);
      expect(PermissionStatus.restricted.isGranted, isFalse);
      expect(PermissionStatus.notDetermined.isGranted, isFalse);
      expect(PermissionStatus.provisional.isGranted, isFalse);
    });

    test('isDenied returns true for denied and permanentlyDenied', () {
      expect(PermissionStatus.denied.isDenied, isTrue);
      expect(PermissionStatus.permanentlyDenied.isDenied, isTrue);
      expect(PermissionStatus.granted.isDenied, isFalse);
      expect(PermissionStatus.restricted.isDenied, isFalse);
    });

    test('isPermanentlyDenied only for permanentlyDenied', () {
      expect(PermissionStatus.permanentlyDenied.isPermanentlyDenied, isTrue);
      expect(PermissionStatus.denied.isPermanentlyDenied, isFalse);
      expect(PermissionStatus.granted.isPermanentlyDenied, isFalse);
    });

    test('isRestricted only for restricted', () {
      expect(PermissionStatus.restricted.isRestricted, isTrue);
      expect(PermissionStatus.denied.isRestricted, isFalse);
    });

    test('isLimited only for limited', () {
      expect(PermissionStatus.limited.isLimited, isTrue);
      expect(PermissionStatus.granted.isLimited, isFalse);
    });

    test('isProvisional only for provisional', () {
      expect(PermissionStatus.provisional.isProvisional, isTrue);
      expect(PermissionStatus.granted.isProvisional, isFalse);
    });

    test('isNotDetermined only for notDetermined', () {
      expect(PermissionStatus.notDetermined.isNotDetermined, isTrue);
      expect(PermissionStatus.granted.isNotDetermined, isFalse);
    });
  });

  group('PermissionCodec', () {
    test('encodePermission uses enum name', () {
      expect(PermissionCodec.encodePermission(Permission.camera), 'camera');
      expect(
        PermissionCodec.encodePermission(Permission.contactsReadOnly),
        'contactsReadOnly',
      );
      expect(
        PermissionCodec.encodePermission(Permission.storageWriteOnly),
        'storageWriteOnly',
      );
    });

    test('decodePermission converts string to Permission', () {
      expect(PermissionCodec.decodePermission('camera'), Permission.camera);
      expect(
        PermissionCodec.decodePermission('contactsReadOnly'),
        Permission.contactsReadOnly,
      );
    });

    test('decodePermission throws for unknown value', () {
      expect(
        () => PermissionCodec.decodePermission('unknownPermission'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('encodeStatus uses enum name', () {
      expect(
        PermissionCodec.encodeStatus(PermissionStatus.granted),
        'granted',
      );
      expect(
        PermissionCodec.encodeStatus(PermissionStatus.permanentlyDenied),
        'permanentlyDenied',
      );
    });

    test('decodeStatus converts string to PermissionStatus', () {
      expect(
        PermissionCodec.decodeStatus('granted'),
        PermissionStatus.granted,
      );
      expect(
        PermissionCodec.decodeStatus('permanentlyDenied'),
        PermissionStatus.permanentlyDenied,
      );
    });

    test('decodeStatus throws for unknown value', () {
      expect(
        () => PermissionCodec.decodeStatus('unknownStatus'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('encodePermissions encodes a list', () {
      final encoded = PermissionCodec.encodePermissions([
        Permission.camera,
        Permission.microphone,
      ]);
      expect(encoded, ['camera', 'microphone']);
    });

    test('decodePermissionStatusMap decodes a map', () {
      final decoded = PermissionCodec.decodePermissionStatusMap({
        'camera': 'granted',
        'microphone': 'denied',
        'location': 'permanentlyDenied',
      });
      expect(decoded, {
        Permission.camera: PermissionStatus.granted,
        Permission.microphone: PermissionStatus.denied,
        Permission.location: PermissionStatus.permanentlyDenied,
      });
    });
  });

  group('PermissionRequestResult', () {
    test('equality works', () {
      const a = PermissionRequestResult(
        permission: Permission.camera,
        status: PermissionStatus.granted,
      );
      const b = PermissionRequestResult(
        permission: Permission.camera,
        status: PermissionStatus.granted,
      );
      const c = PermissionRequestResult(
        permission: Permission.camera,
        status: PermissionStatus.denied,
      );

      expect(a, equals(b));
      expect(a, isNot(equals(c)));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('toString is descriptive', () {
      const result = PermissionRequestResult(
        permission: Permission.microphone,
        status: PermissionStatus.granted,
      );
      expect(
        result.toString(),
        'PermissionRequestResult(permission: Permission.microphone, status: PermissionStatus.granted)',
      );
    });
  });

  group('LocationAccuracy', () {
    test('enum values exist', () {
      expect(LocationAccuracy.precise, isNotNull);
      expect(LocationAccuracy.reduced, isNotNull);
      expect(LocationAccuracy.values.length, 2);
    });
  });

  group('Permission enum', () {
    test('contains read/write variants for contacts', () {
      expect(Permission.values, contains(Permission.contacts));
      expect(Permission.values, contains(Permission.contactsReadOnly));
      expect(Permission.values, contains(Permission.contactsWriteOnly));
    });

    test('contains read/write variants for calendar', () {
      expect(Permission.values, contains(Permission.calendar));
      expect(Permission.values, contains(Permission.calendarReadOnly));
      expect(Permission.values, contains(Permission.calendarWriteOnly));
    });

    test('contains read/write variants for storage', () {
      expect(Permission.values, contains(Permission.storage));
      expect(Permission.values, contains(Permission.storageReadOnly));
      expect(Permission.values, contains(Permission.storageWriteOnly));
    });
  });

  group('CrossPermissionsPlatform', () {
    test('default instance throws UnimplementedError', () {
      final platform = CrossPermissionsPlatform.instance;
      expect(
        () => platform.checkPermission(Permission.camera),
        throwsA(isA<UnimplementedError>()),
      );
      expect(
        () => platform.requestPermission(Permission.camera),
        throwsA(isA<UnimplementedError>()),
      );
      expect(
        () => platform.requestPermissions([Permission.camera]),
        throwsA(isA<UnimplementedError>()),
      );
      expect(
        () => platform.openSettings(),
        throwsA(isA<UnimplementedError>()),
      );
      expect(
        () => platform.permissionStatusStream(Permission.camera),
        throwsA(isA<UnimplementedError>()),
      );
      expect(
        () => platform.shouldShowRationale(Permission.camera),
        throwsA(isA<UnimplementedError>()),
      );
      expect(
        () => platform.getLocationAccuracy(),
        throwsA(isA<UnimplementedError>()),
      );
      expect(
        () => platform.requestTemporaryPreciseLocation(purposeKey: 'test'),
        throwsA(isA<UnimplementedError>()),
      );
    });

    test('can set custom implementation', () {
      final mock = _MockCrossPermissionsPlatform();
      CrossPermissionsPlatform.instance = mock;
      expect(CrossPermissionsPlatform.instance, isA<_MockCrossPermissionsPlatform>());

      // Reset to default for other tests
      // (we can't easily reset since default is private, but for test isolation
      // this is acceptable)
    });
  });
}

/// A mock implementation for testing that the platform instance can be set.
class _MockCrossPermissionsPlatform extends CrossPermissionsPlatform {
  @override
  Future<PermissionStatus> checkPermission(Permission permission) async =>
      PermissionStatus.granted;

  @override
  Future<PermissionStatus> requestPermission(Permission permission) async =>
      PermissionStatus.granted;

  @override
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) async =>
      {for (final p in permissions) p: PermissionStatus.granted};

  @override
  Future<bool> openSettings() async => true;

  @override
  Stream<PermissionStatus> permissionStatusStream(Permission permission) =>
      const Stream.empty();

  @override
  Future<bool> shouldShowRationale(Permission permission) async => false;

  @override
  Future<LocationAccuracy> getLocationAccuracy() async =>
      LocationAccuracy.precise;

  @override
  Future<PermissionStatus> requestTemporaryPreciseLocation({
    required String purposeKey,
  }) async =>
      PermissionStatus.granted;
}

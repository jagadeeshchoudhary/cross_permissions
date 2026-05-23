import 'package:flutter_test/flutter_test.dart';
import 'package:cross_permissions/cross_permissions.dart';

void main() {
  group('CrossPermissions API', () {
    late _MockPlatform mockPlatform;

    setUp(() {
      mockPlatform = _MockPlatform();
      CrossPermissionsPlatform.instance = mockPlatform;
    });

    test('check delegates to platform', () async {
      mockPlatform.checkResult = PermissionStatus.granted;
      final status = await CrossPermissions.check(Permission.camera);
      expect(status, PermissionStatus.granted);
      expect(mockPlatform.lastChecked, Permission.camera);
    });

    test('request delegates to platform', () async {
      mockPlatform.requestResult = PermissionStatus.denied;
      final status = await CrossPermissions.request(Permission.microphone);
      expect(status, PermissionStatus.denied);
      expect(mockPlatform.lastRequested, Permission.microphone);
    });

    test('requestMultiple delegates to platform', () async {
      mockPlatform.requestMultipleResult = {
        Permission.camera: PermissionStatus.granted,
        Permission.microphone: PermissionStatus.denied,
      };
      final results = await CrossPermissions.requestMultiple([
        Permission.camera,
        Permission.microphone,
      ]);
      expect(results[Permission.camera], PermissionStatus.granted);
      expect(results[Permission.microphone], PermissionStatus.denied);
    });

    test('openSettings delegates to platform', () async {
      mockPlatform.openSettingsResult = true;
      final opened = await CrossPermissions.openSettings();
      expect(opened, isTrue);
    });

    test('shouldShowRationale delegates to platform', () async {
      mockPlatform.rationaleResult = true;
      final should = await CrossPermissions.shouldShowRationale(Permission.camera);
      expect(should, isTrue);
    });

    test('locationAccuracy delegates to platform', () async {
      mockPlatform.accuracyResult = LocationAccuracy.reduced;
      final accuracy = await CrossPermissions.locationAccuracy();
      expect(accuracy, LocationAccuracy.reduced);
    });

    test('requestTemporaryPreciseLocation delegates to platform', () async {
      mockPlatform.tempPreciseResult = PermissionStatus.granted;
      final status = await CrossPermissions.requestTemporaryPreciseLocation(
        purposeKey: 'testKey',
      );
      expect(status, PermissionStatus.granted);
      expect(mockPlatform.lastPurposeKey, 'testKey');
    });
  });

  group('Permission extensions', () {
    late _MockPlatform mockPlatform;

    setUp(() {
      mockPlatform = _MockPlatform();
      CrossPermissionsPlatform.instance = mockPlatform;
    });

    test('Permission.check() works', () async {
      mockPlatform.checkResult = PermissionStatus.granted;
      final status = await Permission.camera.check();
      expect(status, PermissionStatus.granted);
    });

    test('Permission.request() works', () async {
      mockPlatform.requestResult = PermissionStatus.permanentlyDenied;
      final status = await Permission.location.request();
      expect(status, PermissionStatus.permanentlyDenied);
    });

    test('List<Permission>.request() works', () async {
      mockPlatform.requestMultipleResult = {
        Permission.camera: PermissionStatus.granted,
        Permission.microphone: PermissionStatus.granted,
      };
      final results = await [Permission.camera, Permission.microphone].request();
      expect(results.length, 2);
      expect(results[Permission.camera], PermissionStatus.granted);
    });

    test('Permission.shouldShowRationale works', () async {
      mockPlatform.rationaleResult = false;
      final should = await Permission.camera.shouldShowRationale;
      expect(should, isFalse);
    });
  });

  group('statusStream', () {
    late _MockPlatform mockPlatform;

    setUp(() {
      mockPlatform = _MockPlatform();
      CrossPermissionsPlatform.instance = mockPlatform;
    });

    test('returns stream from platform', () async {
      final stream = CrossPermissions.statusStream(Permission.location);
      final statuses = await stream.toList();
      expect(statuses, [PermissionStatus.granted, PermissionStatus.denied]);
    });

    test('Permission.statusStream extension works', () async {
      final statuses = await Permission.location.statusStream.toList();
      expect(statuses, [PermissionStatus.granted, PermissionStatus.denied]);
    });
  });
}

class _MockPlatform extends CrossPermissionsPlatform {
  PermissionStatus checkResult = PermissionStatus.notDetermined;
  PermissionStatus requestResult = PermissionStatus.notDetermined;
  Map<Permission, PermissionStatus> requestMultipleResult = {};
  bool openSettingsResult = false;
  bool rationaleResult = false;
  LocationAccuracy accuracyResult = LocationAccuracy.precise;
  PermissionStatus tempPreciseResult = PermissionStatus.notDetermined;

  Permission? lastChecked;
  Permission? lastRequested;
  String? lastPurposeKey;

  @override
  Future<PermissionStatus> checkPermission(Permission permission) async {
    lastChecked = permission;
    return checkResult;
  }

  @override
  Future<PermissionStatus> requestPermission(Permission permission) async {
    lastRequested = permission;
    return requestResult;
  }

  @override
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) async {
    return requestMultipleResult;
  }

  @override
  Future<bool> openSettings() async => openSettingsResult;

  @override
  Stream<PermissionStatus> permissionStatusStream(Permission permission) {
    return Stream.fromIterable([
      PermissionStatus.granted,
      PermissionStatus.denied,
    ]);
  }

  @override
  Future<bool> shouldShowRationale(Permission permission) async =>
      rationaleResult;

  @override
  Future<LocationAccuracy> getLocationAccuracy() async => accuracyResult;

  @override
  Future<PermissionStatus> requestTemporaryPreciseLocation({
    required String purposeKey,
  }) async {
    lastPurposeKey = purposeKey;
    return tempPreciseResult;
  }
}

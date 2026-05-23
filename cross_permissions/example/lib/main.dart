import 'package:flutter/material.dart';
import 'package:cross_permissions/cross_permissions.dart';

void main() {
  runApp(const CrossPermissionsExampleApp());
}

class CrossPermissionsExampleApp extends StatelessWidget {
  const CrossPermissionsExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cross Permissions Demo',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF6750A4),
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF6750A4),
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const PermissionsHomePage(),
    );
  }
}

class PermissionsHomePage extends StatefulWidget {
  const PermissionsHomePage({super.key});

  @override
  State<PermissionsHomePage> createState() => _PermissionsHomePageState();
}

class _PermissionsHomePageState extends State<PermissionsHomePage> {
  final Map<Permission, PermissionStatus> _statuses = {};
  bool _loading = false;

  /// The permissions to display in the demo.
  static const _permissions = [
    Permission.camera,
    Permission.microphone,
    Permission.photos,
    Permission.location,
    Permission.locationAlways,
    Permission.notification,
    Permission.contacts,
    Permission.contactsReadOnly,
    Permission.calendar,
    Permission.calendarWriteOnly,
    Permission.storage,
    Permission.storageReadOnly,
    Permission.bluetooth,
    Permission.sensors,
    Permission.speech,
    Permission.reminders,
    Permission.appTrackingTransparency,
  ];

  @override
  void initState() {
    super.initState();
    _checkAll();
  }

  Future<void> _checkAll() async {
    setState(() => _loading = true);
    for (final permission in _permissions) {
      try {
        final status = await permission.check();
        if (mounted) {
          setState(() => _statuses[permission] = status);
        }
      } catch (e) {
        if (mounted) {
          setState(() => _statuses[permission] = PermissionStatus.notDetermined);
        }
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _requestPermission(Permission permission) async {
    try {
      final status = await permission.request();
      if (mounted) {
        setState(() => _statuses[permission] = status);
        _showSnackBar('${permission.name}: ${status.name}');
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Error requesting ${permission.name}: $e');
      }
    }
  }

  Future<void> _requestAll() async {
    setState(() => _loading = true);
    try {
      final results = await CrossPermissions.requestMultiple(_permissions);
      if (mounted) {
        setState(() => _statuses.addAll(results));
        _showSnackBar('Batch request complete');
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Batch request error: $e');
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _openSettings() async {
    final opened = await CrossPermissions.openSettings();
    if (mounted) {
      _showSnackBar(opened ? 'Settings opened' : 'Could not open settings');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  Color _statusColor(PermissionStatus status) {
    return switch (status) {
      PermissionStatus.granted => Colors.green,
      PermissionStatus.limited => Colors.lightGreen,
      PermissionStatus.provisional => Colors.amber,
      PermissionStatus.notDetermined => Colors.grey,
      PermissionStatus.denied => Colors.orange,
      PermissionStatus.permanentlyDenied => Colors.red,
      PermissionStatus.restricted => Colors.red.shade900,
    };
  }

  IconData _statusIcon(PermissionStatus status) {
    return switch (status) {
      PermissionStatus.granted => Icons.check_circle,
      PermissionStatus.limited => Icons.remove_circle_outline,
      PermissionStatus.provisional => Icons.notifications_paused,
      PermissionStatus.notDetermined => Icons.help_outline,
      PermissionStatus.denied => Icons.cancel_outlined,
      PermissionStatus.permanentlyDenied => Icons.block,
      PermissionStatus.restricted => Icons.lock,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cross Permissions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _checkAll,
            tooltip: 'Refresh all statuses',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
            tooltip: 'Open app settings',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _permissions.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final permission = _permissions[index];
                final status =
                    _statuses[permission] ?? PermissionStatus.notDetermined;
                return ListTile(
                  leading: Icon(
                    _statusIcon(status),
                    color: _statusColor(status),
                  ),
                  title: Text(permission.name),
                  subtitle: Text(
                    status.name,
                    style: TextStyle(color: _statusColor(status)),
                  ),
                  trailing: FilledButton.tonal(
                    onPressed: () => _requestPermission(permission),
                    child: const Text('Request'),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loading ? null : _requestAll,
        icon: const Icon(Icons.checklist),
        label: const Text('Request All'),
      ),
    );
  }
}

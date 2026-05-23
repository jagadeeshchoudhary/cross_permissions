import 'dart:io';

/// Handles opening system settings on Linux desktop environments.
///
/// Linux does not have a single unified "app settings" page like iOS/Android.
/// Instead, we attempt to open the most appropriate settings application for
/// the current desktop environment (GNOME, KDE, XFCE, etc.).
class LinuxSettingsOpener {
  /// Attempts to open the system settings application.
  ///
  /// Tries desktop-environment-specific settings first, then falls back
  /// to generic approaches.
  ///
  /// Returns `true` if a settings application was successfully launched.
  static Future<bool> openSettings() async {
    final desktop = _detectDesktopEnvironment();

    switch (desktop) {
      case _DesktopEnvironment.gnome:
        return _tryCommands([
          const _Command('gnome-control-center', ['privacy']),
          const _Command('gnome-control-center', []),
        ]);
      case _DesktopEnvironment.kde:
        return _tryCommands([
          const _Command('systemsettings5', []),
          const _Command('systemsettings', []),
        ]);
      case _DesktopEnvironment.xfce:
        return _tryCommands([
          const _Command('xfce4-settings-manager', []),
        ]);
      case _DesktopEnvironment.cinnamon:
        return _tryCommands([
          const _Command('cinnamon-settings', ['privacy']),
          const _Command('cinnamon-settings', []),
        ]);
      case _DesktopEnvironment.mate:
        return _tryCommands([
          const _Command('mate-control-center', []),
        ]);
      case _DesktopEnvironment.unknown:
        break;
    }

    // Fallback: try xdg-open with well-known settings URIs, then generic
    // settings applications.
    return _tryCommands([
      const _Command('xdg-open', ['x-settings:']),
      const _Command('gnome-control-center', []),
      const _Command('systemsettings5', []),
      const _Command('xfce4-settings-manager', []),
    ]);
  }

  /// Detects the current desktop environment from environment variables.
  static _DesktopEnvironment _detectDesktopEnvironment() {
    // XDG_CURRENT_DESKTOP can contain colon-separated values like "ubuntu:GNOME".
    final xdgDesktop =
        Platform.environment['XDG_CURRENT_DESKTOP']?.toLowerCase() ?? '';
    final desktopSession =
        Platform.environment['DESKTOP_SESSION']?.toLowerCase() ?? '';

    if (xdgDesktop.contains('gnome') || desktopSession.contains('gnome')) {
      return _DesktopEnvironment.gnome;
    }
    if (xdgDesktop.contains('kde') ||
        xdgDesktop.contains('plasma') ||
        desktopSession.contains('kde') ||
        desktopSession.contains('plasma')) {
      return _DesktopEnvironment.kde;
    }
    if (xdgDesktop.contains('xfce') || desktopSession.contains('xfce')) {
      return _DesktopEnvironment.xfce;
    }
    if (xdgDesktop.contains('cinnamon') ||
        desktopSession.contains('cinnamon')) {
      return _DesktopEnvironment.cinnamon;
    }
    if (xdgDesktop.contains('mate') || desktopSession.contains('mate')) {
      return _DesktopEnvironment.mate;
    }

    return _DesktopEnvironment.unknown;
  }

  /// Tries a list of commands in order, returning `true` as soon as one
  /// launches successfully (exit code 0, or simply starts without error).
  static Future<bool> _tryCommands(List<_Command> commands) async {
    for (final cmd in commands) {
      try {
        final result = await Process.run(
          cmd.executable,
          cmd.arguments,
          runInShell: false,
        );
        // Some settings apps return immediately with code 0 even if they
        // spawn a window in the background. We treat non-negative exit
        // codes as success since the command didn't fail to launch.
        if (result.exitCode >= 0) {
          return true;
        }
      } on ProcessException {
        // Command not found — try the next one.
        continue;
      }
    }
    return false;
  }
}

/// Supported Linux desktop environments.
enum _DesktopEnvironment {
  gnome,
  kde,
  xfce,
  cinnamon,
  mate,
  unknown,
}

/// A command to attempt running.
class _Command {
  final String executable;
  final List<String> arguments;

  const _Command(this.executable, this.arguments);
}

import Foundation

/// Protocol that all permission handlers must conform to.
///
/// Each handler manages a single permission type (e.g., camera, microphone)
/// and knows how to check its status and request it from the user.
protocol PermissionHandler {
    /// The permission name as sent from Dart (e.g., "camera", "microphone").
    var permission: String { get }

    /// Checks the current status of this permission without prompting the user.
    ///
    /// Returns a status string matching `PermissionStatus.name` from Dart:
    /// "granted", "denied", "permanentlyDenied", "restricted", "limited",
    /// "provisional", or "notDetermined".
    func checkStatus() async -> String

    /// Requests this permission from the user.
    ///
    /// Returns the resulting status after the user responds (or if already determined).
    func request() async -> String

    /// Whether this permission is supported on the current platform and OS version.
    var isSupported: Bool { get }
}

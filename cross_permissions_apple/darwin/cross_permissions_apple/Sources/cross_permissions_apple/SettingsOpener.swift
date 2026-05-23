#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

/// Opens the platform-specific app settings page.
enum SettingsOpener {
    /// Opens settings and calls the completion handler with whether it succeeded.
    ///
    /// - iOS: Opens the app's Settings page via `UIApplication.openSettingsURLString`.
    /// - macOS: Opens System Preferences via the `x-apple.systempreferences:` URL scheme.
    static func openSettings(completion: @escaping (Bool) -> Void) {
        #if os(iOS)
        guard let url = URL(string: UIApplication.openSettingsURLString) else {
            completion(false)
            return
        }
        DispatchQueue.main.async {
            UIApplication.shared.open(url, options: [:]) { success in
                completion(success)
            }
        }
        #elseif os(macOS)
        guard let url = URL(string: "x-apple.systempreferences:") else {
            completion(false)
            return
        }
        DispatchQueue.main.async {
            let success = NSWorkspace.shared.open(url)
            completion(success)
        }
        #endif
    }
}

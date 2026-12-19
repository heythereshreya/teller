import AppKit

/// Restarts Teller, for macOS permissions that only take effect after a
/// relaunch (Screen Recording).
@MainActor
enum AppRelauncher {
    /// Opens a fresh copy of Teller, then quits this one. If the new copy
    /// can't be opened, this one keeps running.
    static func relaunch() {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.createsNewApplicationInstance = true
        NSWorkspace.shared.openApplication(
            at: Bundle.main.bundleURL,
            configuration: configuration
        ) { _, error in
            guard error == nil else { return }
            Task { @MainActor in
                NSApplication.shared.terminate(nil)
            }
        }
    }
}

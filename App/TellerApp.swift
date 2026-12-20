import SwiftUI
import TellerCore

/// Teller's entry point: a menu bar app with no Dock icon and no main window
/// (`LSUIElement` is set in project.yml).
@main
struct TellerApp: App {
    @State private var permissions = PermissionMonitor()

    var body: some Scene {
        MenuBarExtra("Teller", systemImage: "ear") {
            MenuContentView(permissions: permissions, mode: AppSettings.watchMode)
        }
        .menuBarExtraStyle(.window)
    }
}

/// Settings that are fixed for now and become user choices later.
enum AppSettings {
    /// Full mode in the founder's test build. Onboarding will let each person
    /// choose, with apps-only (no permissions) as the lightest option.
    static let watchMode: WatchMode = .full
}

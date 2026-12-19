import AppKit
import SwiftUI
import TellerCore

/// The panel that opens from the menu bar icon. For now it shows which
/// permissions Teller has and lets the person grant the missing ones.
struct MenuContentView: View {
    let permissions: PermissionMonitor
    let mode: WatchMode

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            Divider()
            ForEach(mode.requiredPermissions) { permission in
                PermissionRow(
                    permission: permission,
                    state: permissions.report.state(of: permission),
                    onRequest: { permissions.request(permission) }
                )
            }
            if permissions.screenRecordingNeedsRestart {
                restartHint
            }
            Divider()
            footer
        }
        .padding(16)
        .frame(width: 320)
        .task { await refreshWhileOpen() }
    }

    /// Keeps the rows current while the panel is open, so a switch flipped
    /// in System Settings shows up within a second. SwiftUI cancels this task
    /// when the panel closes.
    private func refreshWhileOpen() async {
        while !Task.isCancelled {
            permissions.refresh()
            try? await Task.sleep(for: .seconds(1))
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Teller")
                .font(.headline)
            Text(statusLine)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var statusLine: String {
        let missingCount = permissions.report.missing(for: mode).count
        switch missingCount {
        case 0: return "Ready · \(mode.title)"
        case 1: return "Needs 1 permission · \(mode.title)"
        default: return "Needs \(missingCount) permissions · \(mode.title)"
        }
    }

    private var restartHint: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Turned on Screen Recording? Teller needs a restart to see it.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Button("Restart Teller") { AppRelauncher.relaunch() }
        }
    }

    private var footer: some View {
        HStack {
            Button("Check again") { permissions.refresh() }
            Spacer()
            Button("Quit Teller") { NSApplication.shared.terminate(nil) }
        }
    }
}

/// One permission: its name, why Teller needs it, and what to do next.
private struct PermissionRow: View {
    let permission: Permission
    let state: PermissionState
    let onRequest: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: state == .granted ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(state == .granted ? Color.green : Color.secondary)
                .accessibilityLabel(state == .granted ? "Allowed" : "Not allowed")
            VStack(alignment: .leading, spacing: 2) {
                Text(permission.title)
                Text(permission.reason)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            switch state {
            case .granted:
                EmptyView()
            case .notGranted:
                Button("Allow", action: onRequest)
            case .denied:
                Button("Open Settings", action: onRequest)
            }
        }
    }
}

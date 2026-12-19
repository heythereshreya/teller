import AVFoundation
import AppKit
import ApplicationServices
import CoreGraphics
import Observation
import TellerCore

/// Reads and requests Teller's macOS permissions.
///
/// All macOS calls live here, so the rules about which permissions a mode
/// needs stay in TellerCore, where they are tested.
@MainActor
@Observable
final class PermissionMonitor {
    private(set) var report = PermissionReport(states: [:])

    /// True once the person has been sent to turn on Screen Recording.
    /// macOS only reports that grant to an app after it restarts, so the menu
    /// offers a restart until the grant shows up.
    private(set) var screenRecordingNeedsRestart = false

    init() {
        refresh()
    }

    /// Re-reads every permission. macOS does not announce changes, so the
    /// menu calls this every second while it is open.
    func refresh() {
        report = PermissionReport(states: [
            .accessibility: Self.accessibilityState(),
            .screenRecording: Self.screenRecordingState(),
            .camera: Self.cameraState(),
        ])
        if report.state(of: .screenRecording) == .granted {
            screenRecordingNeedsRestart = false
        }
    }

    /// Asks macOS for a permission.
    ///
    /// Camera has a reliable system prompt. Accessibility and Screen
    /// Recording do not: macOS shows their prompt at most once per app, and
    /// often not at all. For those two, Teller registers itself (so it
    /// appears in the list) and then opens the right page of System Settings.
    func request(_ permission: Permission) {
        guard report.state(of: permission) == .notGranted else {
            openSystemSettings(for: permission)
            return
        }

        switch permission {
        case .accessibility:
            // The literal key avoids reading the C global
            // `kAXTrustedCheckOptionPrompt`, which Swift 6 flags as unsafe
            // across threads.
            let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
            _ = AXIsProcessTrustedWithOptions(options)
            openSystemSettings(for: permission)
        case .screenRecording:
            _ = CGRequestScreenCaptureAccess()
            screenRecordingNeedsRestart = true
            openSystemSettings(for: permission)
        case .camera:
            Task {
                _ = await AVCaptureDevice.requestAccess(for: .video)
                refresh()
            }
        }
    }

    /// Opens the Privacy & Security page for one permission.
    func openSystemSettings(for permission: Permission) {
        let anchor =
            switch permission {
            case .accessibility: "Privacy_Accessibility"
            case .screenRecording: "Privacy_ScreenCapture"
            case .camera: "Privacy_Camera"
            }
        let address = "x-apple.systempreferences:com.apple.preference.security?\(anchor)"
        guard let url = URL(string: address) else { return }
        NSWorkspace.shared.open(url)
    }

    // MARK: - Reading each permission

    /// macOS only says yes or no here, so "no" is treated as not granted yet.
    private static func accessibilityState() -> PermissionState {
        AXIsProcessTrusted() ? .granted : .notGranted
    }

    /// macOS only says yes or no here, so "no" is treated as not granted yet.
    private static func screenRecordingState() -> PermissionState {
        CGPreflightScreenCaptureAccess() ? .granted : .notGranted
    }

    private static func cameraState() -> PermissionState {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: .granted
        case .notDetermined: .notGranted
        case .denied, .restricted: .denied
        @unknown default: .denied
        }
    }
}

/// A macOS privacy permission that Teller may need.
///
/// Teller deliberately never asks for Accessibility: on macOS 27.3 it brings
/// up the red "System & App Protection Override" warning. Which app is in
/// front and idle time need no permission at all.
///
/// The order of `allCases` is the order Teller asks for them in onboarding:
/// the lightest ask first.
public enum Permission: String, CaseIterable, Sendable, Identifiable {
    /// Read window titles, and screen content when a possible moment is
    /// flagged.
    case screenRecording
    /// Look at one camera frame every few seconds in full mode.
    case camera

    public var id: String { rawValue }

    /// Short name shown in the menu.
    public var title: String {
        switch self {
        case .screenRecording: "Screen Recording"
        case .camera: "Camera"
        }
    }

    /// One plain sentence on why Teller needs it.
    public var reason: String {
        switch self {
        case .screenRecording:
            "To read window titles, and the screen only when you might be stuck. Never saved."
        case .camera:
            "To tell if you're at your desk or on your phone. Frames never leave your Mac."
        }
    }
}

/// Whether a permission has been given.
public enum PermissionState: Sendable, Equatable {
    /// The person has allowed it.
    case granted
    /// Not allowed yet, and Teller can still show the system prompt.
    case notGranted
    /// Turned down, or blocked by the Mac's settings. Only System Settings
    /// can change it now.
    case denied
}

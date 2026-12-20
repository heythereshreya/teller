/// How much Teller is allowed to see. Each mode adds one permission to the
/// one before it, matching the choices offered in onboarding.
public enum WatchMode: String, CaseIterable, Sendable, Identifiable {
    /// Which app is in front and idle time. Needs no permission.
    case appsOnly
    /// Apps, plus window titles and screen content when a moment is flagged.
    case screen
    /// Screen mode, plus the camera. Opt-in for everyone except the founder's
    /// own test build.
    case full

    public var id: String { rawValue }

    /// Short name shown in the menu.
    public var title: String {
        switch self {
        case .appsOnly: "Apps only"
        case .screen: "Screen"
        case .full: "Full (screen and camera)"
        }
    }

    /// The permissions this mode needs, in the order Teller asks for them.
    public var requiredPermissions: [Permission] {
        switch self {
        case .appsOnly: []
        case .screen: [.screenRecording]
        case .full: [.screenRecording, .camera]
        }
    }
}

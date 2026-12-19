/// A snapshot of which permissions Teller has, checked against what the
/// current watch mode needs.
public struct PermissionReport: Sendable, Equatable {
    private let states: [Permission: PermissionState]

    /// Creates a report. A permission left out of `states` counts as
    /// `.notGranted`, so a missing check can never look like a grant.
    public init(states: [Permission: PermissionState]) {
        self.states = states
    }

    /// The state of one permission.
    public func state(of permission: Permission) -> PermissionState {
        states[permission] ?? .notGranted
    }

    /// The permissions `mode` needs that are not granted yet, in the order
    /// Teller should ask for them.
    public func missing(for mode: WatchMode) -> [Permission] {
        mode.requiredPermissions.filter { state(of: $0) != .granted }
    }

    /// True when every permission `mode` needs is granted.
    public func isReady(for mode: WatchMode) -> Bool {
        missing(for: mode).isEmpty
    }
}

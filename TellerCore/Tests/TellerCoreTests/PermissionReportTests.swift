import Testing

@testable import TellerCore

@Suite("Permission report")
struct PermissionReportTests {
    @Test("A permission with no recorded state counts as not granted")
    func unknownPermissionIsNotGranted() {
        let report = PermissionReport(states: [:])

        #expect(report.state(of: .camera) == .notGranted)
    }

    @Test("Apps-only mode works with no permissions at all")
    func appsOnlyNeedsNothing() {
        let report = PermissionReport(states: [:])

        #expect(report.isReady(for: .appsOnly))
        #expect(!report.isReady(for: .screen))
    }

    @Test("Screen mode needs only Screen Recording")
    func screenNeedsScreenRecording() {
        let report = PermissionReport(states: [.screenRecording: .granted])

        #expect(report.isReady(for: .screen))
        #expect(!report.isReady(for: .full))
    }

    @Test("Full mode lists every missing permission in asking order")
    func fullModeListsMissingInOrder() {
        let report = PermissionReport(states: [
            .screenRecording: .notGranted,
            .camera: .denied,
        ])

        #expect(report.missing(for: .full) == [.screenRecording, .camera])
    }

    @Test("A denied permission is still missing")
    func deniedIsMissing() {
        let report = PermissionReport(states: [.screenRecording: .denied])

        #expect(report.missing(for: .screen) == [.screenRecording])
    }

    @Test("Full mode is ready once both are granted")
    func fullModeReady() {
        let report = PermissionReport(states: [
            .screenRecording: .granted,
            .camera: .granted,
        ])

        #expect(report.isReady(for: .full))
        #expect(report.missing(for: .full).isEmpty)
    }

    @Test("Each mode needs everything the lighter mode needs")
    func modesBuildOnEachOther() {
        let modes = WatchMode.allCases

        for (lighter, heavier) in zip(modes, modes.dropFirst()) {
            let lighterNeeds = Set(lighter.requiredPermissions)
            let heavierNeeds = Set(heavier.requiredPermissions)
            #expect(lighterNeeds.isStrictSubset(of: heavierNeeds))
        }
    }

    @Test("No mode ever asks for Accessibility")
    func noModeAsksForAccessibility() {
        // Accessibility brings up macOS 27.3's red override warning, so it
        // must never come back as a Permission case.
        let names = Permission.allCases.map(\.rawValue)

        #expect(!names.contains("accessibility"))
    }
}

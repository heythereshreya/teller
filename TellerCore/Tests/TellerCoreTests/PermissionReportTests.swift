import Testing

@testable import TellerCore

@Suite("Permission report")
struct PermissionReportTests {
    @Test("A permission with no recorded state counts as not granted")
    func unknownPermissionIsNotGranted() {
        let report = PermissionReport(states: [:])

        #expect(report.state(of: .camera) == .notGranted)
    }

    @Test("Titles-only mode needs only Accessibility")
    func titlesOnlyNeedsAccessibility() {
        let report = PermissionReport(states: [.accessibility: .granted])

        #expect(report.isReady(for: .titlesOnly))
        #expect(!report.isReady(for: .screen))
    }

    @Test("Full mode lists every missing permission in asking order")
    func fullModeListsMissingInOrder() {
        let report = PermissionReport(states: [
            .accessibility: .granted,
            .screenRecording: .notGranted,
            .camera: .denied,
        ])

        #expect(report.missing(for: .full) == [.screenRecording, .camera])
    }

    @Test("A denied permission is still missing")
    func deniedIsMissing() {
        let report = PermissionReport(states: [.accessibility: .denied])

        #expect(report.missing(for: .titlesOnly) == [.accessibility])
    }

    @Test("Full mode is ready once all three are granted")
    func fullModeReady() {
        let report = PermissionReport(states: [
            .accessibility: .granted,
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
}

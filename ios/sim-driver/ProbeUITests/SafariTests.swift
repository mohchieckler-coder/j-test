import XCTest

final class SafariTests: XCTestCase {
    @MainActor
    func testSafariPlayback() {
        continueAfterFailure = false
        let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
        safari.activate()
        let button = safari.buttons.matching(identifier: "Play test").firstMatch
        let finished = safari.descendants(matching: .any).matching(
            NSPredicate(format: "label CONTAINS %@", "Safari checks complete")
        ).firstMatch
        let onboarding = ["Continue", "Not Now", "Start Browsing", "Maybe Later", "Got It", "Done"]
        let start = ProcessInfo.processInfo.systemUptime
        let deadline = start + 90
        var taps = 0
        var reopened = false
        var nextTap = start

        while ProcessInfo.processInfo.systemUptime < deadline {
            if finished.exists {
                XCTAssertGreaterThan(taps, 0, "The test page completed without a gesture.")
                print("Safari checks complete after \(taps) native taps.")
                return
            }
            if button.exists && button.isHittable {
                if button.isEnabled && ProcessInfo.processInfo.systemUptime >= nextTap {
                    nextTap = ProcessInfo.processInfo.systemUptime + 2
                    button.tap()
                    taps += 1
                }
            } else if taps == 0 {
                // A new simulator can display the Safari welcome sheet before its first tab.
                let sheet = safari.buttons.matching(NSPredicate(format: "label IN %@", onboarding as NSArray)).firstMatch
                if sheet.exists && sheet.isHittable {
                    sheet.tap()
                } else if !reopened && ProcessInfo.processInfo.systemUptime - start > 12 {
                    // Retry via a native link if the welcome flow discarded the first URL.
                    reopened = true
                    let host = XCUIApplication()
                    host.launch()
                    host.descendants(matching: .any).matching(identifier: "Open local test").firstMatch.tap()
                    XCTAssertTrue(safari.wait(for: .runningForeground, timeout: 8))
                }
            }
            Thread.sleep(forTimeInterval: 0.25)
        }
        XCTFail("Safari did not report completion within 90 seconds. Native taps: \(taps).")
    }
}

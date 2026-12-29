import AppKit
import Testing
@testable import Bonbil
@testable import SubscriptionCore

/// Spins the run loop while giving main-actor Tasks a turn, so that Task-based animations also run.
@MainActor func spin(_ seconds: Double) async {
    let end = Date().addingTimeInterval(seconds)
    while Date() < end {
        runLoopStep()
        try? await Task.sleep(for: .milliseconds(10))
    }
}

/// Used while the menu bar panel is open: the panel stops the run loop, and without this nested loop
/// the test process would end too (the real app is not affected because it uses NSApp.run).
@MainActor private func spinBlocking(_ seconds: Double) {
    let end = Date().addingTimeInterval(seconds)
    while Date() < end { runLoopStep() }
}

@MainActor private func runLoopStep() { RunLoop.main.run(until: Date().addingTimeInterval(0.02)) }

/// Briefly shows a real menu bar item, so it runs only on request:
/// SNAPSHOT_DIR=/tmp/x BONBIL_DATA_DIR=/tmp/y swift test --filter AppFlowTests/menuBarPanel
/// Run one test per process, with an empty data folder.
@MainActor @Suite(.enabled(if: ProcessInfo.processInfo.environment["SNAPSHOT_DIR"] != nil
        && ProcessInfo.processInfo.environment["BONBIL_DATA_DIR"] != nil))
struct AppFlowTests {
    private func capture(_ view: NSView, _ name: String) throws {
        let rep = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: rep)
        let out = URL(fileURLWithPath: ProcessInfo.processInfo.environment["SNAPSHOT_DIR"]!)
        try rep.representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent(name + ".png"))
    }

    private func launch() -> AppDelegate {
        NSApplication.shared.setActivationPolicy(.accessory)
        let delegate = AppDelegate()
        delegate.applicationDidFinishLaunching(Notification(name: NSApplication.didFinishLaunchingNotification))
        return delegate
    }

    @Test func newsAfterAnUpdate() async throws {
        let delegate = launch()
        delegate.preferences.value.onboardingDone = true
        delegate.preferences.value.showInMenuBar = false
        delegate.state.news = "1.2.0"
        #expect(delegate.window?.attachedSheet == nil)
        await spin(3)
        let sheet = try #require(delegate.window?.attachedSheet)
        try capture(try #require(sheet.contentView), "flow-news")
        // Return presses the button.
        let key = try #require(NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                                                windowNumber: sheet.windowNumber, context: nil, characters: "\r", charactersIgnoringModifiers: "\r", isARepeat: false, keyCode: 36))
        #expect(sheet.performKeyEquivalent(with: key))
        await spin(1)
        #expect(delegate.window?.attachedSheet == nil && delegate.state.news == nil)
        #expect(delegate.preferences.value.seenVersion == "1.2.0" && !delegate.preferences.value.hasNews(in: "1.2.0"))
        delegate.window?.close()
    }

    @Test func firstRunAndReopen() async throws {
        let delegate = launch()
        // First launch: the window and the splash, nothing in the menu bar yet.
        #expect(delegate.statusItem == nil)
        #expect(delegate.window?.isVisible == true && delegate.state.phase == .splash)
        #expect(delegate.applicationShouldTerminateAfterLastWindowClosed(NSApp))
        await spin(3.6)
        #expect(delegate.state.phase == .onboarding && delegate.statusItem == nil)
        #expect(delegate.window?.contentView?.frame.size == RootView.size)
        try capture(try #require(delegate.window?.contentView), "flow-onboarding")

        // Introduction finished: Bonbil appears in the menu bar, and closing the window does not quit the app.
        delegate.preferences.value.nickname = "Budi"
        delegate.finishOnboarding()
        #expect(delegate.statusItem?.isVisible == true)
        delegate.window?.close()
        #expect(delegate.window == nil && !delegate.applicationShouldTerminateAfterLastWindowClosed(NSApp))

        // Opened again from Finder or Launchpad: a short splash, then straight to the main app.
        _ = delegate.applicationShouldHandleReopen(NSApp, hasVisibleWindows: false)
        #expect(delegate.state.phase == .splash)
        await spin(2.4)
        #expect(delegate.state.phase == .main)
        #expect(delegate.window?.contentView?.frame.size == RootView.size)
        try capture(try #require(delegate.window?.contentView), "flow-main")

        // Menu bar and theme settings apply immediately.
        delegate.preferences.value.theme = .dark
        #expect(delegate.window?.appearance?.name == .darkAqua)
        delegate.preferences.value.showInMenuBar = false
        #expect(delegate.statusItem == nil)
        delegate.preferences.value.showInMenuBar = true
        #expect(delegate.statusItem?.button?.subviews.contains(delegate.mascot) == true && delegate.mascot.image != nil)
        delegate.preferences.value.showInMenuBar = false
        delegate.window?.close()
    }

    /// Not async on purpose, see spinBlocking.
    @Test func menuBarPanel() throws {
        let delegate = launch()
        delegate.store.save(.init(name: "Music", amount: 5, currency: .usd, cycle: Cycle(1, .month), due: Day.today))
        delegate.finishOnboarding()
        delegate.window?.close()
        spinBlocking(0.6)
        let item = try #require(delegate.statusItem)
        let button = try #require(item.button)
        #expect(item.isVisible && button.frame.width > 30)
        #expect(delegate.mascot.image != nil && button.bounds.contains(delegate.mascot.frame))
        // A click on the mascot must still reach the button.
        #expect(delegate.mascot.hitTest(NSPoint(x: delegate.mascot.frame.midX, y: delegate.mascot.frame.midY)) == nil)
        try capture(button, "menubar")

        button.performClick(nil); spinBlocking(0.6)
        #expect(delegate.popover.isShown)
        let first = try #require(delegate.store.sorted.first)
        delegate.preferences.value.language = .en
        delegate.store.save(.init(name: "Test", amount: 1, currency: .usd, cycle: Cycle(1, .month), due: Day.today.adding(-1, .day)))
        #expect(button.accessibilityLabel()?.contains("Late: 1") == true)
        spinBlocking(0.3)
        try capture(button, "menubar-late")
        delegate.store.markPaid(first.id, expectedDue: first.due)
        #expect(delegate.store.lastPaid == first)
        button.performClick(nil); spinBlocking(0.6)
        #expect(!delegate.popover.isShown)
        delegate.preferences.value.showInMenuBar = false
        // The closing panel can stop the run loop a little later, which would end the test process before it reports.
        spinBlocking(1.5)
    }
}

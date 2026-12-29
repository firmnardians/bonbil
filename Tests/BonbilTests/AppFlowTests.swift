import AppKit
import Testing
@testable import Bonbil
@testable import SubscriptionCore

/// Memutar run loop sambil memberi giliran ke Task di main actor, supaya animasi berbasis Task ikut jalan.
@MainActor func spin(_ seconds: Double) async {
    let end = Date().addingTimeInterval(seconds)
    while Date() < end {
        runLoopStep()
        try? await Task.sleep(for: .milliseconds(10))
    }
}

/// Dipakai selama panel menu bar terbuka: panel menghentikan run loop, dan tanpa loop bersarang ini
/// proses tes ikut selesai (aplikasi asli tidak terpengaruh karena memakai NSApp.run).
@MainActor private func spinBlocking(_ seconds: Double) {
    let end = Date().addingTimeInterval(seconds)
    while Date() < end { runLoopStep() }
}

@MainActor private func runLoopStep() { RunLoop.main.run(until: Date().addingTimeInterval(0.02)) }

/// Menampilkan item menu bar sungguhan sebentar, jadi hanya jalan bila diminta:
/// SNAPSHOT_DIR=/tmp/x BONBIL_DATA_DIR=/tmp/y swift test --filter AppFlowTests/menuBarPanel
/// Jalankan satu tes per proses, dengan folder data kosong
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

    @Test func firstRunAndReopen() async throws {
        let delegate = launch()
        // Pertama dibuka: jendela dan splash, belum ada apa pun di menu bar.
        #expect(delegate.statusItem == nil)
        #expect(delegate.window?.isVisible == true && delegate.state.phase == .splash)
        #expect(delegate.applicationShouldTerminateAfterLastWindowClosed(NSApp))
        await spin(3.6)
        #expect(delegate.state.phase == .onboarding && delegate.statusItem == nil)
        #expect(delegate.window?.contentView?.frame.size == RootView.size)
        try capture(try #require(delegate.window?.contentView), "flow-onboarding")

        // Perkenalan selesai: Bonbil muncul di menu bar, dan menutup jendela tidak menutup aplikasi.
        delegate.preferences.value.nickname = "Budi"
        delegate.finishOnboarding()
        #expect(delegate.statusItem?.isVisible == true)
        delegate.window?.close()
        #expect(delegate.window == nil && !delegate.applicationShouldTerminateAfterLastWindowClosed(NSApp))

        // Buka lagi dari Finder/Launchpad: splash singkat, lalu langsung ke aplikasi utama.
        _ = delegate.applicationShouldHandleReopen(NSApp, hasVisibleWindows: false)
        #expect(delegate.state.phase == .splash)
        await spin(2.4)
        #expect(delegate.state.phase == .main)
        #expect(delegate.window?.contentView?.frame.size == RootView.size)
        try capture(try #require(delegate.window?.contentView), "flow-main")

        // Pengaturan menu bar dan tema langsung berlaku.
        delegate.preferences.value.theme = .dark
        #expect(delegate.window?.appearance?.name == .darkAqua)
        delegate.preferences.value.showInMenuBar = false
        #expect(delegate.statusItem == nil)
        delegate.preferences.value.showInMenuBar = true
        #expect(delegate.statusItem?.button?.subviews.contains(delegate.mascot) == true && delegate.mascot.image != nil)
        delegate.preferences.value.showInMenuBar = false
        delegate.window?.close()
    }

    /// Sengaja tidak async, lihat spinBlocking.
    @Test func menuBarPanel() throws {
        let delegate = launch()
        delegate.finishOnboarding()
        delegate.window?.close()
        spinBlocking(0.6)
        let item = try #require(delegate.statusItem)
        let button = try #require(item.button)
        #expect(item.isVisible && button.frame.width > 30)
        #expect(delegate.mascot.image != nil && button.bounds.contains(delegate.mascot.frame))
        // Klik di atas maskot harus tetap sampai ke tombol.
        #expect(delegate.mascot.hitTest(NSPoint(x: delegate.mascot.frame.midX, y: delegate.mascot.frame.midY)) == nil)
        try capture(button, "menubar")

        button.performClick(nil); spinBlocking(0.6)
        #expect(delegate.popover.isShown)
        let first = try #require(delegate.store.sorted.first)
        delegate.preferences.value.language = .en
        delegate.store.save(.init(name: "Tes", amount: 1, currency: .usd, cycle: Cycle(1, .month), due: Day.today.adding(-1, .day)))
        #expect(button.accessibilityLabel()?.contains("Late: 1") == true)
        spinBlocking(0.3)
        try capture(button, "menubar-telat")
        delegate.store.markPaid(first.id, expectedDue: first.due)
        #expect(delegate.store.lastPaid == first)
        button.performClick(nil); spinBlocking(0.6)
        #expect(!delegate.popover.isShown)
        delegate.preferences.value.showInMenuBar = false
    }
}

import AppKit
import SwiftUI
import Testing
@testable import Bonbil
@testable import SubscriptionCore

/// Setelah langganan diubah, layar yang sedang terbuka harus sama persis dengan layar yang baru dibuka.
/// SNAPSHOT_DIR=/tmp/x swift test --filter RefreshTests
@MainActor @Suite(.enabled(if: ProcessInfo.processInfo.environment["SNAPSHOT_DIR"] != nil), .serialized)
struct RefreshTests {
    enum Screen: String, CaseIterable { case subscriptions, home, popover }
    enum Change: String, CaseIterable { case price, dateToOtherSection, paid, delete }

    private let today = Day(2026, 12, 29)

    private func window(_ screen: Screen, _ store: SubscriptionStore, _ preferences: PreferencesStore) -> NSWindow {
        let reminders = ReminderCenter(store: store, preferences: preferences)
        let view: AnyView, size: NSSize
        switch screen {
        case .popover:
            (view, size) = (AnyView(PopoverView(store: store, preferences: preferences, reminders: reminders)), PopoverView.size)
        case .home, .subscriptions:
            let state = AppState(phase: .main)
            state.page = screen == .home ? .home : .subscriptions
            (view, size) = (AnyView(RootView(state: state, store: store, preferences: preferences, reminders: reminders, finishOnboarding: {})), RootView.size)
        }
        let host = NSHostingView(rootView: view.frame(width: size.width, height: size.height))
        host.frame = NSRect(origin: .zero, size: size)
        let window = NSWindow(contentRect: host.frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = host
        return window
    }

    /// Bagian daftar saja; maskot di atas beranimasi sehingga tidak bisa dibandingkan.
    private func pixels(_ window: NSWindow, _ screen: Screen, _ name: String) throws -> Data {
        let view = try #require(window.contentView)
        let rep = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: rep)
        let out = URL(fileURLWithPath: ProcessInfo.processInfo.environment["SNAPSHOT_DIR"]!)
        try rep.representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent("refresh-\(name).png"))
        let scale = CGFloat(rep.pixelsWide) / view.bounds.width
        let top = (screen == .home ? 170 : screen == .popover ? 90 : 0) * scale
        let crop = CGRect(x: 0, y: top, width: CGFloat(rep.pixelsWide), height: CGFloat(rep.pixelsHigh) - top)
        let image = try #require(rep.cgImage?.cropping(to: crop))
        return try #require(NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]))
    }

    // Satu tes per layar supaya bisa dijalankan bersamaan di proses terpisah.
    @Test(arguments: Change.allCases) func subscriptionsPage(change: Change) async throws { try await updatesInPlace(.subscriptions, change) }
    @Test(arguments: Change.allCases) func homePage(change: Change) async throws { try await updatesInPlace(.home, change) }
    @Test(arguments: Change.allCases) func menuBarList(change: Change) async throws { try await updatesInPlace(.popover, change) }

    private func updatesInPlace(_ screen: Screen, _ change: Change) async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("bonbil-refresh-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = SubscriptionStore(directory: dir, today: today), preferences = PreferencesStore(directory: dir)
        preferences.value.onboardingDone = true
        store.save(.init(name: "Domain", amount: 500, currency: .usd, cycle: Cycle(1, .month), due: today))
        store.save(.init(name: "Musik", amount: 55000, currency: .idr, cycle: Cycle(1, .month), due: today.adding(3, .day)))
        let open = window(screen, store, preferences)
        await spin(0.3)
        let before = try pixels(open, screen, "\(screen)-\(change)-before")

        var sub = store.subscriptions[0]
        switch change {
        case .price: sub.amount = 750; store.save(sub)
        case .dateToOtherSection: sub.reschedule(due: today.adding(1, .day), cycle: sub.cycle); store.save(sub)
        case .paid: store.markPaid(sub.id, expectedDue: sub.due)
        case .delete: store.delete(sub.id)
        }
        await spin(0.7)
        let after = try pixels(open, screen, "\(screen)-\(change)-after")
        let fresh = window(screen, store, preferences)
        await spin(0.3)
        let expected = try pixels(fresh, screen, "\(screen)-\(change)-fresh")
        #expect(after != before)
        #expect(after == expected, "\(screen) masih menampilkan data lama setelah \(change)")
    }

    /// Formulir yang masih terbuka tidak boleh menimpa perubahan dari tempat lain (misalnya tombol di notifikasi).
    @Test func openFormClosesWhenItsSubscriptionChanges() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("bonbil-refresh-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = SubscriptionStore(directory: dir, today: today), preferences = PreferencesStore(directory: dir)
        store.save(.init(name: "Domain", amount: 500, currency: .usd, cycle: Cycle(1, .month), due: today))
        let sub = store.subscriptions[0]
        let form = PopoverView(store: store, preferences: preferences, reminders: ReminderCenter(store: store, preferences: preferences), page: .form(sub))
        let host = NSHostingView(rootView: form)
        host.frame = NSRect(origin: .zero, size: PopoverView.size)
        let open = NSWindow(contentRect: host.frame, styleMask: .borderless, backing: .buffered, defer: false)
        open.isReleasedWhenClosed = false
        open.contentView = host
        await spin(0.3)
        store.markPaid(sub.id, expectedDue: sub.due)
        await spin(0.7)
        let fresh = window(.popover, store, preferences)
        await spin(0.3)
        #expect(try pixels(open, .popover, "form-after") == pixels(fresh, .popover, "form-fresh"))
    }
}

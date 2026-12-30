import AppKit
import SwiftUI
import Testing
@testable import Bonbil
@testable import SubscriptionCore

/// After a subscription changes, a screen that is already open must look exactly like a newly opened one.
/// SNAPSHOT_DIR=/tmp/x swift test --filter RefreshTests
@MainActor @Suite(.enabled(if: ProcessInfo.processInfo.environment["SNAPSHOT_DIR"] != nil), .serialized)
struct RefreshTests {
    enum Screen: String, CaseIterable { case subscriptions, home, calendar, spending, popover }
    enum Change: String, CaseIterable { case price, dateToOtherSection, paid, delete }

    private let today = Day(2026, 12, 29)

    private func window(_ screen: Screen, _ store: SubscriptionStore, _ preferences: PreferencesStore) -> NSWindow {
        let reminders = ReminderCenter(store: store, preferences: preferences)
        let view: AnyView, size: NSSize
        switch screen {
        case .popover:
            (view, size) = (AnyView(PopoverView(store: store, preferences: preferences, reminders: reminders, updates: Updates())), PopoverView.size)
        case .home, .subscriptions, .calendar, .spending:
            let state = AppState(phase: .main)
            state.page = screen == .home ? .home : screen == .calendar ? .calendar : screen == .spending ? .spending : .subscriptions
            (view, size) = (AnyView(RootView(state: state, store: store, preferences: preferences, reminders: reminders, updates: Updates(), finishOnboarding: {})), RootView.size)
        }
        let host = NSHostingView(rootView: view.frame(width: size.width, height: size.height))
        host.frame = NSRect(origin: .zero, size: size)
        let window = NSWindow(contentRect: host.frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = host
        return window
    }

    /// Only the list; the mascot above it is animated and cannot be compared.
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

    // One test per screen, so they can run at the same time in separate processes.
    @Test(arguments: Change.allCases) func subscriptionsPage(change: Change) async throws { try await updatesInPlace(.subscriptions, change) }
    @Test(arguments: Change.allCases) func homePage(change: Change) async throws { try await updatesInPlace(.home, change) }
    @Test(arguments: Change.allCases) func calendarPage(change: Change) async throws { try await updatesInPlace(.calendar, change) }
    @Test(arguments: [Change.price, .delete]) func spendingPage(change: Change) async throws { try await updatesInPlace(.spending, change) }
    @Test(arguments: Change.allCases) func menuBarList(change: Change) async throws { try await updatesInPlace(.popover, change) }

    private func updatesInPlace(_ screen: Screen, _ change: Change) async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("bonbil-refresh-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = SubscriptionStore(directory: dir, today: today), preferences = PreferencesStore(directory: dir)
        preferences.value.onboardingDone = true
        store.save(.init(name: "Domain", amount: 500, currency: .usd, cycle: Cycle(1, .month), due: today))
        store.save(.init(name: "Music", amount: 55000, currency: .idr, cycle: Cycle(1, .month), due: today.adding(2, .day)))
        let open = window(screen, store, preferences)
        await spin(0.9)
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
        await spin(0.9)
        let expected = try pixels(fresh, screen, "\(screen)-\(change)-fresh")
        #expect(after != before)
        #expect(after == expected, "\(screen) still shows old data after \(change)")
    }

    /// Real clicks on the calendar: next month, a date, close the date, and back to today.
    @Test func calendarClicks() async throws {
        let store = SubscriptionStore(directory: FileManager.default.temporaryDirectory.appendingPathComponent("bonbil-refresh-\(UUID().uuidString)"), today: today)
        store.save(.init(name: "Music", amount: 9, currency: .usd, cycle: Cycle(1, .month), due: today.adding(-2, .day)))
        store.save(.init(name: "Internet", amount: 45, currency: .usd, cycle: Cycle(1, .month), due: today))
        let size = NSSize(width: 664, height: 606), january = Day(2027, 1, 1)
        func window(_ month: Day? = nil, _ selected: Day? = nil) -> NSWindow {
            let view = NSHostingView(rootView: CalendarView(state: AppState(phase: .main), store: store, month: month, selected: selected)
                .frame(width: size.width, height: size.height))
            view.frame = NSRect(origin: .zero, size: size)
            let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.contentView = view
            return window
        }
        func fresh(_ name: String, _ month: Day? = nil, _ selected: Day? = nil) async throws -> Data {
            let window = window(month, selected)
            await spin(0.9)
            return try pixels(window, .calendar, "clicks-\(name)-fresh")
        }
        let open = window()
        // Clicks only reach a window that is on screen.
        open.orderFrontRegardless()
        defer { open.close() }
        await spin(0.9)
        func click(_ x: CGFloat, _ y: CGFloat, _ name: String) async throws -> Data {
            for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                open.sendEvent(try #require(NSEvent.mouseEvent(with: type, location: NSPoint(x: x, y: size.height - y), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                                                               windowNumber: open.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)))
                await spin(0.05)
            }
            await spin(0.6)
            return try pixels(open, .calendar, "clicks-\(name)")
        }
        let next = try await fresh("next", january), date = try await fresh("date", january, Day(2027, 1, 27)), now = try await fresh("now")
        #expect(try difference(next, date) > 60 && difference(next, now) > 60)
        #expect(try await difference(click(378, 101, "next"), next) < 20)
        #expect(try await difference(click(164, 454, "date"), date) < 20)
        #expect(try await difference(click(626, 193, "close"), next) < 20)
        #expect(try await difference(click(295, 101, "now"), now) < 20)
    }

    /// Real clicks on the spending page: per year, the other currency, then a month in the chart.
    @Test func spendingClicks() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("bonbil-refresh-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = SubscriptionStore(directory: dir, today: today), preferences = PreferencesStore(directory: dir)
        preferences.value.currency = .idr
        store.save(.init(name: "Music", amount: 9, currency: .usd, cycle: Cycle(1, .month), due: today))
        store.save(.init(name: "Internet", amount: 350_000, currency: .idr, cycle: Cycle(1, .month), due: today))
        let size = NSSize(width: 664, height: 760)
        func window(_ period: Spending.Period, _ currency: SubscriptionCore.Currency?, _ opened: Day? = nil) -> NSWindow {
            let view = NSHostingView(rootView: SpendingView(state: AppState(phase: .main), store: store, preferences: preferences, period: period, currency: currency, opened: opened)
                .frame(maxWidth: .infinity, maxHeight: .infinity))
            view.frame = NSRect(origin: .zero, size: size)
            let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.contentView = view
            return window
        }
        func fresh(_ name: String, _ period: Spending.Period, _ currency: SubscriptionCore.Currency?, _ opened: Day? = nil) async throws -> Data {
            let window = window(period, currency, opened)
            await spin(0.9)
            return try pixels(window, .spending, "spending-\(name)-fresh")
        }
        let open = window(.month, nil)
        open.orderFrontRegardless()
        defer { open.close() }
        await spin(0.9)
        func click(_ x: CGFloat, _ y: CGFloat, _ name: String) async throws -> Data {
            for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                open.sendEvent(try #require(NSEvent.mouseEvent(with: type, location: NSPoint(x: x, y: size.height - y), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                                                               windowNumber: open.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)))
                await spin(0.05)
            }
            await spin(0.7)
            return try pixels(open, .spending, "spending-\(name)")
        }
        let year = try await fresh("year", .year, nil), dollars = try await fresh("dollars", .year, .usd)
        #expect(try difference(year, dollars) > 60)
        #expect(try await difference(click(605, 40, "year"), year) < 20)
        #expect(try await difference(click(124, 189, "dollars"), dollars) < 20)
        let march = try await fresh("march", .year, .usd, Day(2027, 3, 1))
        #expect(try difference(dollars, march) > 60)
        #expect(try await difference(click(285, 430, "march"), march) < 20)
        #expect(try await difference(click(285, 430, "closed"), dollars) < 20)

        for name in ["A", "B", "C", "D"] { store.save(.init(name: name, amount: 9, currency: .usd, cycle: Cycle(1, .month), due: today)) }
        // In a smaller window the page scrolls down, so the list is in sight.
        let small = window(.month, .usd)
        small.setContentSize(NSSize(width: size.width, height: 640))
        small.orderFrontRegardless()
        defer { small.close() }
        await spin(0.9)
        func scrollView(_ view: NSView) -> NSScrollView? { view as? NSScrollView ?? view.subviews.lazy.compactMap(scrollView).first }
        let scroll = try #require(small.contentView.flatMap(scrollView))
        let before = scroll.documentVisibleRect.minY, content = try #require(scroll.documentView).frame.height
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            small.sendEvent(try #require(NSEvent.mouseEvent(with: type, location: NSPoint(x: 285, y: 640 - 600), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                                                            windowNumber: small.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)))
            await spin(0.05)
        }
        await spin(0.9)
        let height = try #require(scroll.documentView).frame.height
        #expect(before < 1 && height > content + 50 && scroll.documentVisibleRect.maxY > height - 2)
    }

    /// Real clicks: list one group, add to it, open a group from the spending page, and choose one in the form.
    @Test func groupClicks() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("bonbil-refresh-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = SubscriptionStore(directory: dir, today: today), preferences = PreferencesStore(directory: dir), state = AppState(phase: .main)
        preferences.value.language = .id
        for (group, amount) in [("Bonbil", 150_000), ("Gembil", 210_000), ("Office", 480_000)] {
            store.save(.init(name: "VPS", amount: Decimal(amount), currency: .idr, cycle: Cycle(1, .month), due: today, group: group))
        }
        func click(_ x: CGFloat, _ y: CGFloat, _ view: some View, _ size: NSSize, after first: [(CGFloat, CGFloat)] = []) async throws {
            let host = NSHostingView(rootView: view.frame(width: size.width, height: size.height).bonbilStyle(preferences.value))
            host.frame = NSRect(origin: .zero, size: size)
            let window = NSWindow(contentRect: host.frame, styleMask: .borderless, backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.contentView = host
            window.orderFrontRegardless()
            defer { window.close() }
            await spin(0.8)
            for (x, y) in first + [(x, y)] {
                for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                    window.sendEvent(try #require(NSEvent.mouseEvent(with: type, location: NSPoint(x: x, y: size.height - y), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                                                                     windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)))
                    await spin(0.05)
                }
                await spin(0.3)
            }
        }
        let page = NSSize(width: 664, height: 620), list = SubscriptionsView(state: state, store: store)
        try await click(195, 88, list, page)
        #expect(state.group == "Gembil")
        try await click(590, 42, list, page)
        #expect(state.editing?.subscription == nil && state.editing?.group == "Gembil")
        try await click(52, 88, list, page)
        #expect(state.group == nil)

        // Below the total and the three most expensive ones: the first row is the largest group.
        try await click(60, 459, SpendingView(state: state, store: store, preferences: preferences), NSSize(width: 564, height: 900))
        #expect(state.group == "Office" && state.page == .subscriptions)

        var saved: Subscription?
        let form = FormView(original: store.subscriptions[0], today: today, currency: .idr, groups: Subscription.groups(in: store.subscriptions),
                            save: { saved = $0 }, delete: { _ in }, cancel: {})
        try await click(238, 785, form, NSSize(width: 430, height: 820), after: [(120, 615)])
        #expect(saved?.group == "Gembil" && saved?.name == "VPS")
        saved = nil
        // A click on the chosen group clears it.
        try await click(238, 785, form, NSSize(width: 430, height: 820), after: [(49, 615)])
        #expect(saved != nil && saved?.group == nil)
    }

    /// The largest difference between two images after shrinking them, because rows can settle a fraction of a pixel apart after an animation.
    private func difference(_ a: Data, _ b: Data) throws -> Int {
        let small = try [a, b].map { data in
            let image = try #require(NSBitmapImageRep(data: data)?.cgImage), width = 83, height = 76
            var bytes = [UInt8](repeating: 0, count: width * height * 4)
            let context = try #require(CGContext(data: &bytes, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                                 space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            context.interpolationQuality = .high
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            context.flush()
            return bytes
        }
        return zip(small[0], small[1]).map { abs(Int($0) - Int($1)) }.max() ?? 0
    }

    /// A form that is still open must not overwrite changes made elsewhere, such as from a notification button.
    @Test func openFormClosesWhenItsSubscriptionChanges() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("bonbil-refresh-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = SubscriptionStore(directory: dir, today: today), preferences = PreferencesStore(directory: dir)
        store.save(.init(name: "Domain", amount: 500, currency: .usd, cycle: Cycle(1, .month), due: today))
        let sub = store.subscriptions[0]
        let form = PopoverView(store: store, preferences: preferences, reminders: ReminderCenter(store: store, preferences: preferences), updates: Updates(), page: .form(sub))
        let host = NSHostingView(rootView: form)
        host.frame = NSRect(origin: .zero, size: PopoverView.size)
        let open = NSWindow(contentRect: host.frame, styleMask: .borderless, backing: .buffered, defer: false)
        open.isReleasedWhenClosed = false
        open.contentView = host
        await spin(0.9)
        store.markPaid(sub.id, expectedDue: sub.due)
        await spin(0.7)
        let fresh = window(.popover, store, preferences)
        await spin(0.9)
        #expect(try pixels(open, .popover, "form-after") == pixels(fresh, .popover, "form-fresh"))
    }
}

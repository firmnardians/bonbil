import AppKit
import SwiftUI
import Testing
@testable import Bonbil
@testable import SubscriptionCore

/// Saves images of the interface: SNAPSHOT_DIR=/tmp/x swift test --filter SnapshotTests
@MainActor @Suite(.enabled(if: ProcessInfo.processInfo.environment["SNAPSHOT_DIR"] != nil))
struct SnapshotTests {
    private let out = URL(fileURLWithPath: ProcessInfo.processInfo.environment["SNAPSHOT_DIR"] ?? "/tmp")
    private let today = Day(2026, 12, 29)

    private func makeStore(filled: Bool) -> SubscriptionStore {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("bonbil-snap-\(UUID().uuidString)")
        let store = SubscriptionStore(directory: dir, today: today)
        guard filled else { return store }
        func add(_ n: String, _ a: Decimal, _ c: SubscriptionCore.Currency, _ y: Cycle, _ d: Day, _ u: String? = nil) {
            store.save(.init(name: n, amount: a, currency: c, cycle: y, due: d, payURL: u))
        }
        add("Online course", 24, .usd, Cycle(1, .month), Day(2026, 12, 27), "example.com")
        add("Music", Decimal(string: "12.5")!, .usd, Cycle(1, .month), today, "example.com")
        add("Internet", 350000, .idr, Cycle(1, .year), today, "example.com")
        add("AI subscription", 18, .usd, Cycle(1, .month), Day(2027, 1, 1), "example.com")
        add("Movies & TV", 540000, .idr, Cycle(3, .year), Day(2027, 3, 14))
        add("Cloud storage", 5, .usd, Cycle(1, .month), today)
        let paid = store.subscriptions.last!
        store.markPaid(paid.id, expectedDue: paid.due)
        return store
    }

    /// Renders as an active window, so switches that are on keep their color.
    private final class ActiveWindow: NSWindow {
        override var isKeyWindow: Bool { true }
        override var isMainWindow: Bool { true }
        @objc var hasKeyAppearance: Bool { true }
        @objc var hasMainAppearance: Bool { true }
    }

    private func write(_ view: NSView, _ name: String, dark: Bool = false, wait: Double = 1,
                       active: Bool = false, clear: Bool = false) async throws {
        let window = (active ? ActiveWindow.self : NSWindow.self)
            .init(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        window.backgroundColor = clear ? .clear : .windowBackgroundColor
        window.isOpaque = !clear
        window.contentView = view
        view.layoutSubtreeIfNeeded()
        await spin(wait)
        let rep = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: rep)
        try rep.representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent(name + ".png"))
    }

    private func host(_ view: some View, _ size: NSSize) -> NSView {
        let host = NSHostingView(rootView: view.frame(width: size.width, height: size.height).background(Color(nsColor: .windowBackgroundColor)))
        host.frame = NSRect(origin: .zero, size: size)
        return host
    }

    private func prefs(_ change: (inout Preferences) -> Void) -> PreferencesStore {
        let store = PreferencesStore(directory: FileManager.default.temporaryDirectory.appendingPathComponent("bonbil-snap-\(UUID().uuidString)"))
        var p = Preferences()
        p.language = .id; p.currency = .idr; p.nickname = "Budi"; p.onboardingDone = true
        change(&p)
        store.value = p
        return store
    }

    private func root(_ store: SubscriptionStore, _ preferences: PreferencesStore, _ phase: AppState.Phase,
                      _ page: AppState.Page = .home, size: NSSize = RootView.size, updates: Updates? = nil, loginBlocked: Bool = false) -> NSView {
        let state = AppState(phase: phase)
        let reminders = ReminderCenter(store: store, preferences: preferences)
        reminders.isLoginBlocked = loginBlocked
        state.page = page
        return host(RootView(state: state, store: store, preferences: preferences,
                             reminders: reminders, updates: updates ?? Updates(), finishOnboarding: {}), size)
    }

    private func form(_ sub: SubscriptionCore.Subscription?, _ p: PreferencesStore, calendar: Bool = false) -> NSView {
        host(FormView(original: sub, today: today, currency: p.value.currency, calendarOpen: calendar,
                      save: { _ in }, delete: { _ in }, cancel: {}).bonbilStyle(p.value), NSSize(width: 430, height: 600))
    }

    @Test func popover() async throws {
        let store = makeStore(filled: true), p = prefs { _ in }, empty = makeStore(filled: false)
        let reminders = ReminderCenter(store: store, preferences: p)
        try await write(host(PopoverView(store: store, preferences: p, reminders: reminders, updates: Updates()), PopoverView.size), "list")
        let dark = prefs { $0.language = .en; $0.mascotColor = .pink }
        try await write(host(PopoverView(store: empty, preferences: dark, reminders: reminders, updates: Updates()), PopoverView.size), "empty", dark: true)
    }

    @Test func forms() async throws {
        let store = makeStore(filled: true)
        try await write(form(nil, prefs { $0.language = .en }), "form-new", dark: true)
        try await write(form(store.subscriptions[1], prefs { $0.language = .en }), "form-edit-usd")
        try await write(form(store.subscriptions[2], prefs { $0.mascotColor = .pink }, calendar: true), "form-calendar", dark: true, wait: 0.9)
        let small = PopoverView(store: store, preferences: prefs { $0.language = .en }, reminders: ReminderCenter(store: store, preferences: prefs { _ in }), updates: Updates(), page: .form(nil))
        try await write(host(small, PopoverView.size), "form-popover")
        try await write(form(store.subscriptions[4], prefs { $0.language = .ja; $0.mascotColor = .blue }), "form-custom-ja")
    }

    @Test func mainWindow() async throws {
        let store = makeStore(filled: true)
        try await write(root(store, prefs { $0.language = .en }, .main), "home-en")
        try await write(root(store, prefs { $0.language = .zhHans; $0.mascotColor = .purple }, .main, .subscriptions), "subscriptions-zh", dark: true)
        try await write(root(store, prefs { $0.mascotColor = .pink }, .main, .support), "support")
        try await write(root(makeStore(filled: false), prefs { _ in }, .main), "home-empty")
        for language in Language.allCases {
            try await write(root(store, prefs { $0.language = language; $0.mascotColor = .pink }, .main, .settings),
                            "settings-\(language.rawValue)", dark: language == .ko)
            // A tall window, so the Data section at the bottom is visible too.
            try await write(root(store, prefs { $0.language = language; $0.mascotColor = .pink }, .main, .settings, size: NSSize(width: 860, height: 1240)),
                            "settings-full-\(language.rawValue)", dark: language == .en)
        }
    }

    /// Cards must keep a comfortable width in every window size.
    @Test func windowSizes() async throws {
        let store = makeStore(filled: true)
        for (name, size) in [("small", NSSize(width: 760, height: 560)), ("normal", RootView.size), ("wide", NSSize(width: 1400, height: 860))] {
            for page in [AppState.Page.home, .subscriptions, .spending, .settings] {
                try await write(root(store, prefs { _ in }, .main, page, size: size), "size-\(page)-\(name)", active: true)
            }
        }
        for language in Language.allCases {
            try await write(root(store, prefs { $0.language = language }, .main, .home, size: NSSize(width: 760, height: 700)), "size-home-\(language.rawValue)", active: true)
        }
    }

    @Test func calendar() async throws {
        let store = makeStore(filled: true), small = NSSize(width: 760, height: 560)
        store.save(.init(name: "Gym", amount: 9, currency: .usd, cycle: Cycle(1, .week), due: Day(2026, 12, 30)))
        for language in Language.allCases {
            try await write(root(store, prefs { $0.language = language }, .main, .calendar), "calendar-\(language.rawValue)", dark: language == .ko)
        }
        try await write(root(store, prefs { $0.language = .id; $0.mascotColor = .pink }, .main, .calendar, size: small), "calendar-small")
        try await write(root(store, prefs { $0.language = .en; $0.mascotColor = .blue }, .main, .calendar, size: NSSize(width: 1400, height: 900)), "calendar-large")
        try await write(root(makeStore(filled: false), prefs { $0.language = .en }, .main, .calendar), "calendar-empty")
        for (name, month, selected) in [("next", Day(2027, 1, 1), Day?.none), ("selected", Day(2027, 1, 1), Day(2027, 1, 27)), ("quiet", Day(2026, 11, 1), nil)] {
            let p = prefs { $0.language = .en; $0.mascotColor = .purple }
            let view = CalendarView(state: AppState(phase: .main), store: store, month: month, selected: selected)
            try await write(host(view.background(SoftBackground()).bonbilStyle(p.value), NSSize(width: 664, height: 606)), "calendar-\(name)")
        }
    }

    @Test func spending() async throws {
        let store = makeStore(filled: true)
        store.save(.init(name: "Gym", amount: 9, currency: .usd, cycle: Cycle(1, .week), due: Day(2026, 12, 30)))
        for language in Language.allCases {
            try await write(root(store, prefs { $0.language = language }, .main, .spending), "spending-\(language.rawValue)", dark: language == .ko)
        }
        let one = makeStore(filled: false)
        for (name, amount, cycle, due) in [("Internet", 350_000, Cycle(1, .month), Day(2027, 1, 5)), ("Kursus online", 180_000, Cycle(1, .month), Day(2027, 1, 9)),
                                           ("Desain", 1_200_000, Cycle(1, .year), Day(2027, 3, 14)), ("Musik", 55_000, Cycle(1, .month), Day(2027, 1, 2)),
                                           ("Penyimpanan", 45_000, Cycle(1, .month), Day(2027, 1, 20)), ("Berita", 30_000, Cycle(1, .month), Day(2027, 1, 21))] {
            one.save(.init(name: name, amount: Decimal(amount), currency: .idr, cycle: cycle, due: due))
        }
        let purple = prefs { $0.mascotColor = .purple }
        try await write(root(one, purple, .main, .spending, size: NSSize(width: 860, height: 760)), "spending-one", active: true)
        try await write(root(one, purple, .main, .spending, size: NSSize(width: 760, height: 560)), "spending-small")
        try await write(root(makeStore(filled: false), purple, .main, .spending), "spending-empty")
        for language in Language.allCases {
            let p = prefs { $0.language = language; $0.mascotColor = .orange }
            let month = SpendingView(state: AppState(phase: .main), store: store, preferences: p, currency: .usd, opened: Day(2027, 3, 1))
            try await write(host(month.background(SoftBackground()).bonbilStyle(p.value), NSSize(width: 664, height: 960)), "spending-month-\(language.rawValue)", dark: language == .ko)
        }
        let year = SpendingView(state: AppState(phase: .main), store: one, preferences: purple, period: .year)
        try await write(host(year.background(SoftBackground()).bonbilStyle(purple.value), NSSize(width: 664, height: 700)), "spending-year")
    }

    /// Servers of several projects share a name; the group tells them apart inside the app only.
    @Test func groups() async throws {
        let store = makeStore(filled: false)
        for (name, amount, cycle, due, group) in [
            ("VPS", 150_000, Cycle(1, .month), today, "Bonbil"), ("VPS", 210_000, Cycle(1, .month), Day(2027, 1, 2), "Gembil"),
            ("VPS", 480_000, Cycle(1, .month), Day(2027, 1, 14), "Office"), ("Domain", 220_000, Cycle(1, .year), Day(2027, 1, 14), "Bonbil"),
            ("Layanan penyimpanan cadangan", 90_000, Cycle(3, .month), Day(2027, 2, 3), "Proyek dengan nama yang panjang"), ("Musik", 55_000, Cycle(1, .month), Day(2027, 1, 5), nil),
        ] {
            store.save(.init(name: name, amount: Decimal(amount), currency: .idr, cycle: cycle, due: due, payURL: "example.com", group: group))
        }
        for (name, size) in [("small", NSSize(width: 760, height: 560)), ("normal", RootView.size)] {
            for page in [AppState.Page.home, .subscriptions, .calendar] {
                try await write(root(store, prefs { _ in }, .main, page, size: size), "group-\(page)-\(name)", active: true)
            }
        }
        try await write(root(store, prefs { _ in }, .main, .spending, size: NSSize(width: 760, height: 1100)), "group-spending", active: true)
        for language in Language.allCases {
            let p = prefs { $0.language = language }
            let view = FormView(original: store.subscriptions[0], today: today, currency: .idr, groups: Subscription.groups(in: store.subscriptions),
                                save: { _ in }, delete: { _ in }, cancel: {}).bonbilStyle(p.value)
            try await write(host(view, NSSize(width: 430, height: 820)), "group-form-\(language.rawValue)", dark: language == .ko, active: true)
        }
        let p = prefs { _ in }
        try await write(host(PopoverView(store: store, preferences: p, reminders: ReminderCenter(store: store, preferences: p), updates: Updates()), PopoverView.size), "group-panel", active: true)
        let bar = NSImageView(image: StatusImage.make(StatusColumn.columns(for: store.subscriptions, today: today, .id)))
        bar.frame = NSRect(origin: .zero, size: bar.image!.size)
        try await write(bar, "group-menubar", clear: true)
        for language in Language.allCases {
            let tomorrow = NSImageView(image: StatusImage.make(StatusColumn.columns(for: store.subscriptions, today: today, text: .tomorrow, language)))
            tomorrow.frame = NSRect(origin: .zero, size: tomorrow.image!.size)
            try await write(tomorrow, "tomorrow-menubar-\(language.rawValue)", wait: 0.1)
            let settings = prefs { $0.language = language; $0.menuBarText = .tomorrow }
            try await write(root(store, settings, .main, .settings, size: NSSize(width: 760, height: 1240)), "tomorrow-settings-\(language.rawValue)", wait: 0.5, active: true)
        }
    }

    @Test func onboarding() async throws {
        let store = makeStore(filled: false)
        for (step, language) in zip(OnboardingView.Step.allCases, [Language.en, .ko, .ja, .zhHans]) {
            let p = prefs { $0.onboardingDone = false; $0.language = language; $0.mascotColor = .pink }
            let view = OnboardingView(store: store, preferences: p, reminders: ReminderCenter(store: store, preferences: p), step: step, finish: {})
                .bonbilStyle(p.value)
            try await write(host(view, RootView.size), "onboarding-\(step)", dark: step == .hello)
        }
        for language in [Language.en, .id, .ko, .zhHans] {
            let p = prefs { $0.onboardingDone = false; $0.language = language; $0.mascotColor = .pink }
            let view = OnboardingView(store: store, preferences: p, reminders: ReminderCenter(store: store, preferences: p), step: .first, finish: {})
                .background(SoftBackground()).bonbilStyle(p.value)
            try await write(host(view, RootView.size), "first-\(language.rawValue)", dark: language != .id)
        }
        try await write(root(store, prefs { $0.onboardingDone = false; $0.language = .en }, .splash), "splash", wait: 1.2)
    }

    @Test func updates() async throws {
        let store = makeStore(filled: true)
        for language in Language.allCases {
            let p = prefs { $0.language = language; $0.mascotColor = language == .id ? .purple : .orange }
            let ready = Updates(phase: .ready(version: "1.2.0"), isAvailable: true)
            try await write(host(PopoverView(store: store, preferences: p, reminders: ReminderCenter(store: store, preferences: p), updates: ready), PopoverView.size),
                            "update-panel-\(language.rawValue)", dark: language == .ko, active: true)
        }
        for language in Language.allCases {
            let p = prefs { $0.language = language; $0.mascotColor = language == .id ? .purple : .orange }
            let view = NSHostingView(rootView: WhatsNewView(version: "1.4.1", close: {}).bonbilStyle(p.value))
            view.frame = NSRect(origin: .zero, size: view.fittingSize)
            try await write(view, "news-\(language.rawValue)", dark: language == .ko, active: true)
        }
        for language in Language.allCases {
            try await write(root(store, prefs { $0.language = language }, .main, .settings, size: NSSize(width: 760, height: 1240),
                                 updates: Updates(phase: .upToDate, isAvailable: true), loginBlocked: true), "update-note-\(language.rawValue)", active: true)
        }
        let phases: [(String, Updates.Phase)] = [("idle", .idle), ("newest", .upToDate), ("downloading", .downloading(0.42)), ("ready", .ready(version: "1.2.0")),
                                                 ("installing", .installing), ("offline", .failed(whileInstalling: false)), ("failed", .failed(whileInstalling: true))]
        for (name, phase) in phases {
            try await write(root(store, prefs { $0.language = name == "idle" ? .en : .id }, .main, .settings, size: NSSize(width: 860, height: 1180),
                                 updates: Updates(phase: phase, isAvailable: true)), "update-settings-\(name)", active: true)
        }
    }

    /// Source images for the README, assembled by design/screenshots.sh.
    @Test func readme() async throws {
        let store = SubscriptionStore(directory: FileManager.default.temporaryDirectory.appendingPathComponent("bonbil-snap-\(UUID().uuidString)"), today: today)
        for (name, amount, cycle, due) in [
            ("Music", "10.99", Cycle(1, .month), today), ("Internet", "45", Cycle(1, .month), Day(2026, 12, 31)),
            ("AI subscription", "20", Cycle(1, .month), Day(2027, 1, 3)), ("Movies & TV", "15.49", Cycle(1, .month), Day(2027, 1, 12)),
            ("Cloud storage", "29.99", Cycle(1, .year), Day(2027, 3, 14)), ("Online course", "120", Cycle(1, .year), Day(2027, 6, 2)),
        ] {
            store.save(.init(name: name, amount: Decimal(string: amount)!, currency: .usd, cycle: cycle, due: due, payURL: "example.com"))
        }
        let light = prefs { $0.language = .en; $0.currency = .usd; $0.nickname = "Sam" }
        let dark = prefs { $0.language = .en; $0.currency = .usd; $0.nickname = "Sam"; $0.mascotColor = .purple }
        let reminders = ReminderCenter(store: store, preferences: light)
        try await write(root(store, light, .main), "readme-home", active: true)
        try await write(root(store, light, .main, .subscriptions), "readme-subscriptions", active: true)
        try await write(root(store, light, .main, .spending, size: NSSize(width: 860, height: 740)), "readme-spending", active: true)
        try await write(root(store, dark, .main, .settings), "readme-settings", dark: true, active: true)
        try await write(form(store.subscriptions[1], light, calendar: true), "readme-form", wait: 0.9, active: true)
        try await write(host(PopoverView(store: store, preferences: light, reminders: reminders, updates: Updates()), PopoverView.size), "readme-panel", active: true)

        let january = SubscriptionStore(directory: FileManager.default.temporaryDirectory.appendingPathComponent("bonbil-snap-\(UUID().uuidString)"), today: Day(2027, 1, 3))
        for (name, amount, day) in [("AI subscription", "20", 3), ("Movies & TV", "15.49", 12), ("Cloud storage", "2.99", 14),
                                    ("Online course", "24", 21), ("Internet", "45", 29), ("Music", "10.99", 29)] {
            january.save(.init(name: name, amount: Decimal(string: amount)!, currency: .usd, cycle: Cycle(1, .month), due: Day(2027, 1, day), payURL: "example.com"))
        }
        try await write(root(january, light, .main, .calendar), "readme-month", active: true)

        // The real menu bar text, with the mascot in the same place as in MascotView.
        let title = StatusImage.make(StatusColumn.columns(for: store.subscriptions, today: today, .en))
        let mascot = try #require(MascotImage.menuBar(Mood(subscriptions: store.subscriptions, today: today), .orange))
        let bar = NSImageView(image: NSImage(size: title.size, flipped: false) { rect in
            title.draw(in: rect)
            mascot.draw(in: NSRect(x: 0, y: 0, width: StatusImage.mascotSize, height: StatusImage.mascotSize))
            return true
        })
        bar.frame = NSRect(origin: .zero, size: title.size)
        try await write(bar, "readme-menubar", clear: true)
    }

    @Test func artwork() {
        for color in Preferences.MascotColor.allCases {
            #expect(MascotImage.blink(color) != nil)
            for mood in Mood.allCases {
                #expect(MascotImage.menuBar(mood, color)?.representations.count == 2 && MascotImage.large(mood, color) != nil)
            }
        }
    }
}

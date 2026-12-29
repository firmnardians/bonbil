import AppKit
import Combine
import SubscriptionCore
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    let state = AppState()
    private(set) var store: SubscriptionStore!
    private(set) var preferences: PreferencesStore!
    private(set) var statusItem: NSStatusItem?
    private(set) var window: NSWindow?
    private var reminders: ReminderCenter!
    let updates = Updates()
    let popover = NSPopover()
    let mascot = MascotView()
    private var observers: Set<AnyCancellable> = []

    // MARK: App life cycle

    func applicationDidFinishLaunching(_ notification: Notification) {
        store = SubscriptionStore(directory: Self.dataDirectory)
        preferences = PreferencesStore(directory: Self.dataDirectory)
        reminders = ReminderCenter(store: store, preferences: preferences)
        if let version = Self.version, preferences.value.hasNews(in: version) { state.news = version }
        updates.start(automatic: preferences.value.looksForUpdates)
        reminders.onOpen = { [weak self] in self?.openFromNotification() }

        popover.behavior = .transient
        popover.contentSize = PopoverView.size
        popover.contentViewController = NSHostingController(rootView: PopoverView(
            store: store, preferences: preferences, reminders: reminders, updates: updates,
            openApp: { [weak self] in
                self?.popover.performClose(nil)
                self?.openWindow(splash: false)
            }))

        store.onChange = { [weak self] in self?.refresh() }
        preferences.onChange = { [weak self] in self?.applyPreferences() }
        applyPreferences()
        reminders.start()

        // The day changed, the Mac woke from sleep, or the time zone changed.
        let center = NotificationCenter.default
        Publishers.MergeMany(
            center.publisher(for: .NSCalendarDayChanged),
            center.publisher(for: .NSSystemClockDidChange),
            center.publisher(for: .NSSystemTimeZoneDidChange),
            NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didWakeNotification)
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] _ in self?.refresh() }
        .store(in: &observers)

        // Opened automatically at login: only appear in the menu bar, with no window or splash.
        if !(Self.launchedAtLogin && preferences.value.isMenuBarActive) { openWindow(splash: true) }
    }

    func applicationDidBecomeActive(_ notification: Notification) { reminders?.refreshPermission() }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        openWindow(splash: window == nil)
        return false
    }

    /// Without the menu bar item there is no other way to open Bonbil, so closing the window quits the app.
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        !preferences.value.isMenuBarActive
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard updates.cancelBeforeQuitting() else { return .terminateNow }
        // A timer in every run loop mode, because AppKit waits for the reply in a mode of its own.
        let timer = Timer(timeInterval: 0.5, repeats: false) { _ in
            MainActor.assumeIsolated { NSApp.reply(toApplicationShouldTerminate: true) }
        }
        RunLoop.main.add(timer, forMode: .common)
        RunLoop.main.add(timer, forMode: .modalPanel)
        return .terminateLater
    }

    private static var dataDirectory: URL {
        if let custom = ProcessInfo.processInfo.environment["BONBIL_DATA_DIR"], !custom.isEmpty {
            return URL(fileURLWithPath: custom, isDirectory: true)
        }
        return URL.applicationSupportDirectory.appending(path: "Bonbil", directoryHint: .isDirectory)
    }

    private static var version: String? { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String }

    private static var launchedAtLogin: Bool {
        let event = NSAppleEventManager.shared().currentAppleEvent
        return event?.eventID == AEEventID(kAEOpenApplication)
            && event?.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))?.enumCodeValue == OSType(keyAELaunchedAsLogInItem)
    }

    // MARK: Main window

    func openWindow(splash: Bool) {
        if window == nil {
            state.phase = splash ? .splash : preferences.value.onboardingDone ? .main : .onboarding
            let window = NSWindow(contentRect: NSRect(origin: .zero, size: RootView.size),
                                  styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                                  backing: .buffered, defer: false)
            window.title = "Bonbil"
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.isReleasedWhenClosed = false
            window.isMovableByWindowBackground = true
            window.delegate = self
            window.contentView = NSHostingView(rootView: RootView(
                state: state, store: store, preferences: preferences, reminders: reminders, updates: updates,
                finishOnboarding: { [weak self] in self?.finishOnboarding() }))
            window.contentMinSize = NSSize(width: 760, height: 560)
            window.setContentSize(RootView.size)
            window.center()
            self.window = window
            applyTheme()
        }
        reminders.refreshPermission()
        // Show in the Dock only while the window is open.
        NSApp.setActivationPolicy(.regular)
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }

    func windowWillClose(_ notification: Notification) {
        guard (notification.object as? NSWindow) === window else { return }
        window?.contentView = nil
        window = nil
        state.editing = nil
        state.page = .home
        if preferences.value.isMenuBarActive { NSApp.setActivationPolicy(.accessory) }
    }

    func finishOnboarding() {
        if let version = Self.version { preferences.value.seenVersion = version }
        preferences.value.onboardingDone = true
        if preferences.value.remindersEnabled { reminders.requestPermission() }
    }

    @objc private func openSettings() {
        openWindow(splash: false)
        guard preferences.value.onboardingDone else { return }
        state.phase = .main
        state.page = .settings
    }

    @objc private func checkForUpdates() {
        openSettings()
        updates.check()
    }

    private func openFromNotification() {
        if statusItem != nil { showPopover() } else { openWindow(splash: false) }
    }

    // MARK: Preferences and menu bar

    private func applyPreferences() {
        NSApp.mainMenu = makeMenu(preferences.value.language)
        applyTheme()
        updates.setAutomatic(preferences.value.looksForUpdates)
        if preferences.value.isMenuBarActive, statusItem == nil {
            let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
            item.autosaveName = "Bonbil"
            item.button?.target = self
            item.button?.action = #selector(togglePopover)
            if let button = item.button { mascot.attach(to: button) }
            statusItem = item
        } else if !preferences.value.isMenuBarActive, let item = statusItem {
            popover.performClose(nil)
            mascot.removeFromSuperview()
            NSStatusBar.system.removeStatusItem(item)
            statusItem = nil
        }
        refresh()
    }

    /// Set per window, not on NSApp.appearance, so the menu bar text keeps following the menu bar.
    private func applyTheme() {
        let appearance: NSAppearance? = switch preferences.value.theme {
        case .system: nil
        case .light: NSAppearance(named: .aqua)
        case .dark: NSAppearance(named: .darkAqua)
        }
        window?.appearance = appearance
        popover.appearance = appearance
    }

    private func refresh() {
        if store.today != .today { store.today = .today }
        reminders.reschedule()
        guard let button = statusItem?.button else { return }
        let prefs = preferences.value
        let columns = StatusColumn.columns(for: store.subscriptions, today: store.today, text: prefs.menuBarText, prefs.language)
        let title = StatusImage.make(columns)
        button.image = title
        mascot.update(Mood(subscriptions: store.subscriptions, today: store.today), prefs.mascotColor, titleWidth: title.size.width)
        let headline = Wording.headline(store.subscriptions, today: store.today, prefs.language)
        button.setAccessibilityLabel(columns.isEmpty ? "Bonbil: \(headline)"
            : columns.map { "\($0.label): \($0.value)" }.joined(separator: ", "))
        button.toolTip = headline
    }

    @objc private func togglePopover() {
        popover.isShown ? popover.performClose(nil) : showPopover()
    }

    private func showPopover() {
        guard let button = statusItem?.button, !popover.isShown else { return }
        refresh()
        reminders.refreshPermission()
        NSApp.activate()
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
    }

    // MARK: Menus

    private func makeMenu(_ lang: Language) -> NSMenu {
        func menu(_ title: String, _ items: [(String, Selector, String)?]) -> NSMenuItem {
            let submenu = NSMenu(title: title)
            for item in items {
                if let (name, action, key) = item {
                    submenu.addItem(withTitle: name, action: action, keyEquivalent: key)
                } else {
                    submenu.addItem(.separator())
                }
            }
            let holder = NSMenuItem()
            holder.submenu = submenu
            return holder
        }
        let app = menu("Bonbil", [
            (lang.about, #selector(NSApplication.orderFrontStandardAboutPanel(_:)), ""),
            (lang.checkForUpdates, #selector(checkForUpdates), ""), nil,
            (lang.settings + "…", #selector(openSettings), ","), nil,
            (lang.hide, #selector(NSApplication.hide(_:)), "h"),
            (lang.quit, #selector(NSApplication.terminate(_:)), "q"),
        ])
        for item in app.submenu?.items ?? [] where [#selector(openSettings), #selector(checkForUpdates)].contains(item.action) {
            item.target = self
            if item.action == #selector(checkForUpdates) { item.isHidden = !updates.isAvailable }
        }
        let main = NSMenu()
        main.items = [
            app,
            // Cmd+C/V in text fields depends on this menu.
            menu(lang.edit, [
                (lang.undo, Selector(("undo:")), "z"), (lang.redo, Selector(("redo:")), "Z"), nil,
                (lang.cut, #selector(NSText.cut(_:)), "x"),
                (lang.copy, #selector(NSText.copy(_:)), "c"),
                (lang.paste, #selector(NSText.paste(_:)), "v"),
                (lang.selectAll, #selector(NSText.selectAll(_:)), "a"),
            ]),
            menu(lang.window, [
                (lang.minimize, #selector(NSWindow.performMiniaturize(_:)), "m"),
                (lang.close, #selector(NSWindow.performClose(_:)), "w"),
            ]),
        ]
        return main
    }
}

import SubscriptionCore
import SwiftUI

struct LanguagePicker: View {
    @Binding var language: Language
    @Environment(\.lang) private var lang

    var body: some View {
        Picker(lang.language, selection: $language) {
            ForEach(Language.allCases, id: \.self) { Text($0.displayName).tag($0) }
        }
        .labelsHidden().pickerStyle(.menu).fixedSize()
    }
}

struct SettingsView: View {
    @ObservedObject var state: AppState
    @ObservedObject var store: SubscriptionStore
    @ObservedObject var preferences: PreferencesStore
    @ObservedObject var reminders: ReminderCenter
    @ObservedObject var updates: Updates
    @Environment(\.lang) private var lang

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(lang.settings).font(.bonbil(24, .bold))
                appearance.enter(.unfold)
                reminderSettings.enter(.unfold, 2)
                menuBar.enter(.unfold, 4)
                if updates.isAvailable { updateSettings.enter(.unfold, 5) }
                data.enter(.unfold, 6)
            }
            .padding(24)
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
    }

    private var appearance: some View {
        section(lang.appearance) {
            row("person.fill", lang.nickname) {
                SoftField(label: lang.nickname, prompt: lang.nickname, text: $preferences.value.nickname).frame(width: 190)
            }
            row("globe", lang.language) { LanguagePicker(language: $preferences.value.language) }
            row("banknote.fill", lang.currency, detail: lang.currencyNote) {
                Picker(lang.currency, selection: $preferences.value.currency) {
                    ForEach(SubscriptionCore.Currency.choices, id: \.self) { Text("\($0.name(lang)) (\($0.symbol))").tag($0) }
                }
                .labelsHidden().fixedSize()
            }
            row("circle.lefthalf.filled", lang.theme) {
                HStack(spacing: 6) {
                    theme(.system, lang.themeSystem, "sparkles")
                    theme(.light, lang.themeLight, "sun.max.fill")
                    theme(.dark, lang.themeDark, "moon.fill")
                }
            }
            row("paintpalette.fill", lang.mascotColor, last: true) {
                HStack(spacing: 6) {
                    ForEach(Preferences.MascotColor.allCases, id: \.self) { color in
                        let selected = preferences.value.mascotColor == color
                        Button { preferences.value.mascotColor = color } label: {
                            BonbilView(mood: .happy, size: 40).environment(\.mascotColor, color)
                                .padding(4)
                                .background(RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .fill(color.accent.opacity(selected ? 0.18 : 0)))
                                .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .strokeBorder(color.accent.opacity(selected ? 1 : 0), lineWidth: 2))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain).help(color.name(lang)).accessibilityLabel(color.name(lang))
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
            }
        }
    }

    private var reminderSettings: some View {
        let on = preferences.value.remindersEnabled
        return section(lang.reminders) {
            row("bell.fill", lang.sendReminders, last: !on) {
                toggle(lang.sendReminders, Binding(
                    get: { on }, set: { preferences.value.remindersEnabled = $0; if $0 { reminders.requestPermission() } }))
            }
            if on {
                row("calendar", lang.remindMe) {
                    HStack(spacing: 5) {
                        ForEach(Preferences.offsetChoices, id: \.self) { offset in
                            Chip(title: offset == 0 ? lang.dueDay : lang.daysBeforeShort(offset),
                                 selected: preferences.value.reminderOffsets.contains(offset)) {
                                preferences.value.toggleOffset(offset)
                            }
                            .help(offset == 0 ? lang.dueDay : lang.daysBefore(offset))
                        }
                    }
                }
                if preferences.value.reminderOffsets.isEmpty { note(lang.pickOneDay, isError: true) }
                row("clock.fill", lang.time, last: true) {
                    Picker(lang.time, selection: $preferences.value.reminderHour) {
                        ForEach(0..<24, id: \.self) { Text(lang.hour($0)).tag($0) }
                    }
                    .labelsHidden().fixedSize()
                }
            }
        }
    }

    private var menuBar: some View {
        let on = preferences.value.showInMenuBar
        return section(lang.menuBar) {
            row("menubar.rectangle", lang.showInMenuBar, last: !on) {
                toggle(lang.showInMenuBar, Binding(get: { on }, set: {
                    preferences.value.showInMenuBar = $0
                    if !$0, reminders.opensAtLogin { reminders.setOpensAtLogin(false) }
                }))
            }
            if on {
                row("textformat", lang.menuBarText) {
                    Picker(lang.menuBarText, selection: $preferences.value.menuBarText) {
                        Text(lang.textFull).tag(Preferences.MenuBarText.full)
                        Text(lang.textToday).tag(Preferences.MenuBarText.today)
                        Text(lang.textTomorrow).tag(Preferences.MenuBarText.tomorrow)
                        Text(lang.textNone).tag(Preferences.MenuBarText.none)
                    }
                    .labelsHidden().fixedSize()
                }
                row("power", lang.openAtLogin, last: !reminders.isLoginBlocked) {
                    toggle(lang.openAtLogin, Binding(get: { reminders.opensAtLogin }, set: { reminders.setOpensAtLogin($0) }))
                }
                if reminders.isLoginBlocked {
                    row("exclamationmark.triangle.fill", lang.loginBlocked, detail: lang.loginBlockedHelp, last: true) {
                        Button(lang.openList, action: reminders.openLoginItems).buttonStyle(.pill(.soft, .small))
                    }
                }
            }
        }
    }

    private var updateSettings: some View {
        section(lang.updates) {
            row("sparkles", lang.updateAutomatically, detail: lang.updateNote) {
                toggle(lang.updateAutomatically, $preferences.value.looksForUpdates)
            }
            row("info.circle.fill", "\(lang.version) \(version ?? "")", detail: updateStatus, last: true) {
                switch updates.phase {
                case .ready: Button(lang.install, action: updates.install).buttonStyle(.pill(.filled, .small))
                case .checking, .downloading, .installing: ProgressView().controlSize(.small)
                case .idle, .upToDate, .failed: Button(lang.checkNow, action: updates.check).buttonStyle(.pill(.soft, .small))
                }
            }
        }
    }

    private var updateStatus: String? {
        switch updates.phase {
        case .idle: nil
        case .checking: lang.checking
        case .upToDate: lang.upToDate
        case .downloading(let part): lang.downloading(Int((part * 100).rounded()))
        case .ready(let version): lang.updateReady(version)
        case .installing: lang.installing
        case .failed(let whileInstalling): whileInstalling ? lang.installFailed : lang.checkFailed
        }
    }

    private var data: some View {
        section(lang.data) {
            row("externaldrive.fill", lang.backup) {
                HStack(spacing: 7) {
                    Button(lang.export) { Backup.export(store, lang) }.buttonStyle(.pill(.soft, .small)).disabled(store.subscriptions.isEmpty)
                    Button(lang.importFile) { Backup.restore(store, lang) }.buttonStyle(.pill(.soft, .small))
                }
            }
            row("hand.wave.fill", lang.introduction, last: version == nil || updates.isAvailable) {
                Button(lang.replay) { state.phase = .onboarding }.buttonStyle(.pill(.soft, .small))
            }
            if let version, !updates.isAvailable {
                row("info.circle.fill", lang.version, last: true) { Text(version).font(.bonbil(13)).foregroundStyle(.secondary) }
            }
        } footer: {
            VStack(alignment: .leading, spacing: 13) {
                explain("lock.fill", .green, lang.dataHereTitle, lang.dataHere)
                explain("trash.fill", .blue, lang.dataDeleteTitle, lang.dataDelete)
                explain("exclamationmark.triangle.fill", .orange, lang.dataLossTitle, lang.dataLoss)
            }
            .frame(maxWidth: .infinity, alignment: .leading).card().padding(.top, 4)
        }
    }

    private func explain(_ icon: String, _ color: Color, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 11) {
            Image(systemName: icon).font(.system(size: 13, weight: .semibold)).foregroundStyle(color).frame(width: 20, height: 18)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.bonbil(13.5, .semibold))
                Text(text).font(.bonbil(12.5)).foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var version: String? { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String }

    private func theme(_ value: Preferences.Theme, _ title: String, _ icon: String) -> some View {
        Chip(title: title, icon: icon, selected: preferences.value.theme == value) { preferences.value.theme = value }
    }

    private func toggle(_ title: String, _ value: Binding<Bool>) -> some View {
        Toggle(title, isOn: value).labelsHidden().toggleStyle(.switch)
    }

    private func note(_ text: String, isError: Bool) -> some View {
        Text(text).font(.bonbil(12)).foregroundStyle(isError ? Color.red : .secondary).padding(.vertical, 6)
    }

    private func section(_ title: String, @ViewBuilder _ content: () -> some View,
                         @ViewBuilder footer: () -> some View = { EmptyView() }) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.bonbil(13, .bold)).foregroundStyle(.secondary).padding(.horizontal, 4)
            VStack(alignment: .leading, spacing: 0, content: content).card(padding: 0).padding(.vertical, 1)
            footer()
        }
    }

    private func row(_ icon: String, _ title: String, detail: String? = nil, last: Bool = false,
                     @ViewBuilder _ control: () -> some View) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 11) {
                Image(systemName: icon).font(.system(size: 13, weight: .semibold)).foregroundStyle(.tint).frame(width: 20)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(.bonbil(14, .medium)).lineLimit(2)
                    if let detail {
                        Text(detail).font(.bonbil(11.5)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 10)
                control()
            }
            .padding(.horizontal, 14).padding(.vertical, 8).frame(minHeight: 46)
            if !last { Divider().padding(.leading, 45) }
        }
    }
}

import Combine
import Foundation

public struct Preferences: Codable, Equatable, Sendable {
    public enum Theme: String, Codable, CaseIterable, Sendable { case system, light, dark }
    public enum MascotColor: String, Codable, CaseIterable, Sendable { case oranye, pink, ungu, biru }
    public enum MenuBarText: String, Codable, CaseIterable, Sendable { case full, today, none }

    public static let offsetChoices = [14, 7, 3, 1, 0]

    public var nickname = ""
    public var language = Language.en
    /// Hanya untuk langganan baru. Tiap langganan menyimpan mata uangnya sendiri.
    public var currency = Currency.regional()
    public var theme = Theme.system
    public var mascotColor = MascotColor.oranye
    public var onboardingDone = false
    public var remindersEnabled = true
    public var reminderOffsets = [7, 3, 1, 0]
    public var reminderHour = 9
    public var showInMenuBar = true
    public var menuBarText = MenuBarText.full

    public init() {}

    /// Kunci yang hilang atau tidak dikenal memakai nilai bawaan, supaya versi lama dan baru tetap cocok.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func read<T: Decodable>(_ key: CodingKeys, _ fallback: T) -> T {
            (try? c.decodeIfPresent(T.self, forKey: key)) ?? fallback
        }
        nickname = read(.nickname, nickname)
        language = read(.language, language)
        currency = read(.currency, currency)
        theme = read(.theme, theme)
        mascotColor = read(.mascotColor, mascotColor)
        onboardingDone = read(.onboardingDone, onboardingDone)
        remindersEnabled = read(.remindersEnabled, remindersEnabled)
        reminderOffsets = read(.reminderOffsets, reminderOffsets).filter(Self.offsetChoices.contains)
        reminderHour = min(23, max(0, read(.reminderHour, reminderHour)))
        showInMenuBar = read(.showInMenuBar, showInMenuBar)
        menuBarText = read(.menuBarText, menuBarText)
    }

    /// Bonbil baru muncul di menu bar setelah perkenalan selesai.
    public var isMenuBarActive: Bool { onboardingDone && showInMenuBar }

    public mutating func toggleOffset(_ offset: Int) {
        if reminderOffsets.contains(offset) {
            reminderOffsets.removeAll { $0 == offset }
        } else {
            reminderOffsets = (reminderOffsets + [offset]).sorted(by: >)
        }
    }
}

@MainActor
public final class PreferencesStore: ObservableObject {
    @Published public var value: Preferences {
        didSet {
            guard value != oldValue else { return }
            persist()
            onChange?()
        }
    }

    public var onChange: (() -> Void)?
    private let fileURL: URL

    public init(directory: URL) {
        fileURL = directory.appendingPathComponent("preferences.json")
        value = (try? JSONDecoder().decode(Preferences.self, from: Data(contentsOf: fileURL))) ?? Preferences()
    }

    private func persist() {
        try? FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try? encoder.encode(value).write(to: fileURL, options: .atomic)
    }
}

import Combine
import Foundation

public struct Preferences: Codable, Equatable, Sendable {
    public enum Theme: String, Codable, CaseIterable, Sendable { case system, light, dark }
    public enum MascotColor: String, Codable, CaseIterable, Sendable {
        case orange, pink, purple, blue

        /// Version 1.0.0 saved three colors under Indonesian names, so those still have to load.
        public init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            let saved = try container.decode(String.self)
            let name = ["oranye": "orange", "ungu": "purple", "biru": "blue"][saved] ?? saved
            guard let color = Self(rawValue: name) else {
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unknown color: \(saved)")
            }
            self = color
        }
    }
    public enum MenuBarText: String, Codable, CaseIterable, Sendable { case full, today, tomorrow, none }

    public static let offsetChoices = [14, 7, 3, 1, 0]

    public var nickname = ""
    public var language = Language.en
    /// Only for new subscriptions. Each subscription stores its own currency.
    public var currency = Currency.regional()
    public var theme = Theme.system
    public var mascotColor = MascotColor.orange
    public var onboardingDone = false
    public var remindersEnabled = true
    public var reminderOffsets = [7, 3, 1, 0]
    public var reminderHour = 9
    public var showInMenuBar = true
    public var menuBarText = MenuBarText.full
    public var looksForUpdates = true
    /// The version whose news was already shown.
    public var seenVersion = ""

    public init() {}

    /// Missing or unknown keys use their defaults, so older and newer versions stay compatible.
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
        looksForUpdates = read(.looksForUpdates, looksForUpdates)
        seenVersion = read(.seenVersion, seenVersion)
    }

    /// Bonbil appears in the menu bar only after the introduction is finished.
    public var isMenuBarActive: Bool { onboardingDone && showInMenuBar }

    /// True once after an update. New users see the introduction instead.
    public func hasNews(in version: String) -> Bool {
        onboardingDone && seenVersion != version && !language.whatsNew(in: version).isEmpty
    }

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

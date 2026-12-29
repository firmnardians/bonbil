import Foundation

public enum Language: String, Codable, CaseIterable, Sendable {
    case en, id, ko, zhHans = "zh-Hans", ja

    /// The English name so that everyone understands it, plus the native name for its speakers.
    public var displayName: String {
        switch self {
        case .en: "English"
        case .id: "Indonesian (Bahasa Indonesia)"
        case .ko: "Korean (한국어)"
        case .zhHans: "Chinese (简体中文)"
        case .ja: "Japanese (日本語)"
        }
    }

    public var locale: Locale {
        Locale(identifier: self("en_GB", "id_ID", "ko_KR", "zh_Hans_CN", "ja_JP"))
    }

    /// All five translations are required, so a missing one fails the build.
    func callAsFunction(_ en: String, _ id: String, _ ko: String, _ zh: String, _ ja: String) -> String {
        switch self {
        case .en: en
        case .id: id
        case .ko: ko
        case .zhHans: zh
        case .ja: ja
        }
    }
}

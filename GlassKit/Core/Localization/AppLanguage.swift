import Foundation

/// In-app languages. `.system` follows the device preferred language.
enum AppLanguage: String, Codable, CaseIterable, Identifiable {
    case system
    case simplifiedChinese
    case english

    var id: String { rawValue }

    /// Resolves `.system` to a concrete language using the device preferences.
    var effective: AppLanguage {
        guard self == .system else { return self }
        let preferred = Locale.preferredLanguages.first ?? "en"
        return preferred.hasPrefix("zh") ? .simplifiedChinese : .english
    }

    var localizedTitle: LocalizedText {
        switch self {
        case .system: LocalizedText(zhHans: "跟随系统", en: "System")
        case .simplifiedChinese: LocalizedText(zhHans: "简体中文", en: "简体中文")
        case .english: LocalizedText(zhHans: "English", en: "English")
        }
    }
}

/// A piece of user facing text with both supported languages.
/// Used for engine data (risk catalogue, signing modes, plugin notes) where the
/// content is data rather than a UI label.
struct LocalizedText: Codable, Hashable, Sendable {
    let zhHans: String
    let en: String

    init(zhHans: String, en: String) {
        self.zhHans = zhHans
        self.en = en
    }

    func value(for language: AppLanguage) -> String {
        language.effective == .english ? en : zhHans
    }
}

extension LocalizedText {
    static func zh(_ text: String) -> LocalizedText {
        LocalizedText(zhHans: text, en: text)
    }
}

enum AppAppearance: String, Codable, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var localizedTitle: LocalizedText {
        switch self {
        case .system: LocalizedText(zhHans: "跟随系统", en: "System")
        case .light: LocalizedText(zhHans: "浅色", en: "Light")
        case .dark: LocalizedText(zhHans: "深色", en: "Dark")
        }
    }
}

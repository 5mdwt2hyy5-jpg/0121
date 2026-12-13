import Foundation

enum BeautyFontStyle: String, Codable, CaseIterable, Identifiable, Hashable {
    case system
    case rounded
    case serif
    case monospaced

    var id: String { rawValue }

    var localizedTitle: LocalizedText {
        switch self {
        case .system: LocalizedText(zhHans: "系统", en: "System")
        case .rounded: LocalizedText(zhHans: "圆润", en: "Rounded")
        case .serif: LocalizedText(zhHans: "衬线", en: "Serif")
        case .monospaced: LocalizedText(zhHans: "等宽", en: "Monospaced")
        }
    }
}

enum BeautyAccent: String, Codable, CaseIterable, Identifiable, Hashable {
    case sky
    case mint
    case sand
    case graphite

    var id: String { rawValue }

    var localizedTitle: LocalizedText {
        switch self {
        case .sky: LocalizedText(zhHans: "天蓝", en: "Sky")
        case .mint: LocalizedText(zhHans: "薄荷", en: "Mint")
        case .sand: LocalizedText(zhHans: "暖沙", en: "Sand")
        case .graphite: LocalizedText(zhHans: "石墨", en: "Graphite")
        }
    }

    /// Desaturated swatch values. Purple is intentionally absent.
    var rgb: (red: Double, green: Double, blue: Double) {
        switch self {
        case .sky: (0.36, 0.60, 0.85)
        case .mint: (0.30, 0.66, 0.60)
        case .sand: (0.74, 0.62, 0.45)
        case .graphite: (0.38, 0.40, 0.44)
        }
    }
}

enum BeautyBackground: String, Codable, CaseIterable, Identifiable, Hashable {
    case pureWhite
    case paper
    case mist

    var id: String { rawValue }

    var localizedTitle: LocalizedText {
        switch self {
        case .pureWhite: LocalizedText(zhHans: "纯白", en: "Pure white")
        case .paper: LocalizedText(zhHans: "纸感", en: "Paper")
        case .mist: LocalizedText(zhHans: "薄雾", en: "Mist")
        }
    }
}

/// A local, GlassKit-only beauty preset. It never modifies another app; it
/// only describes the look the user is designing.
struct BeautyScheme: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var channel: SocialChannel
    var font: BeautyFontStyle
    var accent: BeautyAccent
    var background: BeautyBackground
    var cornerRadius: Double
    var createdAt: Date
    var updatedAt: Date

    static let defaultCornerRadius: Double = 22
    static let cornerRadiusRange: ClosedRange<Double> = 8...28

    init(
        id: UUID = UUID(),
        name: String,
        channel: SocialChannel,
        font: BeautyFontStyle = .system,
        accent: BeautyAccent = .sky,
        background: BeautyBackground = .pureWhite,
        cornerRadius: Double = BeautyScheme.defaultCornerRadius,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.channel = channel
        self.font = font
        self.accent = accent
        self.background = background
        self.cornerRadius = cornerRadius
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isValid: Bool {
        !trimmedName.isEmpty
    }

    static func newDraft(channel: SocialChannel) -> BeautyScheme {
        BeautyScheme(name: "", channel: channel)
    }

    mutating func applyDefaults() {
        font = .system
        accent = .sky
        background = .pureWhite
        cornerRadius = BeautyScheme.defaultCornerRadius
        updatedAt = Date()
    }
}

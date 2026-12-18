import SwiftUI

/// Original built-in bubble designs. They use vector shapes and emoji-style
/// decorations only; no third-party images or characters are bundled.
struct BubbleDesign: Identifiable, Hashable {
    let id: String
    let name: LocalizedText
    let shape: BubbleShape
    let decoration: String?
    let primaryHex: String
    let secondaryHex: String
    let backgroundHex: String
    let glass: Bool
    let gradient: Bool
    let animation: Bool
    let borderWidth: Double
    let category: LocalizedText
}

enum BubbleCatalog {
    static let all: [BubbleDesign] = [
        BubbleDesign(id: "cat", name: LocalizedText(zhHans: "猫咪气泡", en: "Cat bubble"), shape: .cat, decoration: "🐱", primaryHex: "#FF9F7A", secondaryHex: "#FFD3B8", backgroundHex: "#FFF7F1", glass: false, gradient: false, animation: true, borderWidth: 0, category: LocalizedText(zhHans: "创意卡通", en: "Cartoon")),
        BubbleDesign(id: "bear", name: LocalizedText(zhHans: "小熊气泡", en: "Bear bubble"), shape: .bear, decoration: "🐻", primaryHex: "#B98662", secondaryHex: "#E7C7A8", backgroundHex: "#FBF5EE", glass: false, gradient: false, animation: false, borderWidth: 0, category: LocalizedText(zhHans: "创意卡通", en: "Cartoon")),
        BubbleDesign(id: "bunny", name: LocalizedText(zhHans: "兔耳气泡", en: "Bunny bubble"), shape: .bunny, decoration: "🐰", primaryHex: "#F3A7C3", secondaryHex: "#FFE0EC", backgroundHex: "#FFF8FB", glass: false, gradient: false, animation: true, borderWidth: 0, category: LocalizedText(zhHans: "创意卡通", en: "Cartoon")),
        BubbleDesign(id: "duck", name: LocalizedText(zhHans: "小黄鸭气泡", en: "Duck bubble"), shape: .duck, decoration: "🐥", primaryHex: "#FFD23F", secondaryHex: "#FFEAA0", backgroundHex: "#FFFDF3", glass: false, gradient: false, animation: false, borderWidth: 2, category: LocalizedText(zhHans: "创意卡通", en: "Cartoon")),
        BubbleDesign(id: "cloud", name: LocalizedText(zhHans: "云朵气泡", en: "Cloud bubble"), shape: .cloud, decoration: "☁️", primaryHex: "#A7C7FF", secondaryHex: "#E1EEFF", backgroundHex: "#F4F9FF", glass: false, gradient: true, animation: true, borderWidth: 0, category: LocalizedText(zhHans: "透明装饰", en: "Translucent")),
        BubbleDesign(id: "glass", name: LocalizedText(zhHans: "透明亚克力", en: "Acrylic bubble"), shape: .glass, decoration: nil, primaryHex: "#7FD3FF", secondaryHex: "#CBEEFF", backgroundHex: "#EEF8FF", glass: true, gradient: false, animation: false, borderWidth: 1.5, category: LocalizedText(zhHans: "透明装饰", en: "Translucent")),
        BubbleDesign(id: "frosted", name: LocalizedText(zhHans: "磨砂玻璃", en: "Frosted glass"), shape: .glass, decoration: "❄️", primaryHex: "#9DB8D8", secondaryHex: "#D7E5F5", backgroundHex: "#F2F6FB", glass: true, gradient: false, animation: true, borderWidth: 1, category: LocalizedText(zhHans: "透明装饰", en: "Translucent")),
        BubbleDesign(id: "gradient", name: LocalizedText(zhHans: "透明渐变", en: "Gradient bubble"), shape: .rounded, decoration: nil, primaryHex: "#8EB7FF", secondaryHex: "#F0CFFF", backgroundHex: "#F7F5FF", glass: false, gradient: true, animation: false, borderWidth: 0, category: LocalizedText(zhHans: "透明装饰", en: "Translucent")),
        BubbleDesign(id: "bow", name: LocalizedText(zhHans: "蝴蝶结气泡", en: "Bow bubble"), shape: .bow, decoration: "🎀", primaryHex: "#FF8FB3", secondaryHex: "#FFD9E5", backgroundHex: "#FFF6FA", glass: false, gradient: false, animation: false, borderWidth: 0, category: LocalizedText(zhHans: "少女萌系", en: "Sweet")),
        BubbleDesign(id: "heart", name: LocalizedText(zhHans: "爱心气泡", en: "Heart bubble"), shape: .heart, decoration: nil, primaryHex: "#FF7B95", secondaryHex: "#FFD0DA", backgroundHex: "#FFF5F7", glass: false, gradient: true, animation: true, borderWidth: 0, category: LocalizedText(zhHans: "少女萌系", en: "Sweet")),
        BubbleDesign(id: "cloudsweet", name: LocalizedText(zhHans: "云朵甜心", en: "Sweet cloud"), shape: .cloud, decoration: "💗", primaryHex: "#FFB4D3", secondaryHex: "#FFF0F7", backgroundHex: "#FFF9FC", glass: true, gradient: false, animation: true, borderWidth: 1, category: LocalizedText(zhHans: "少女萌系", en: "Sweet")),
        BubbleDesign(id: "star", name: LocalizedText(zhHans: "星星装饰", en: "Star bubble"), shape: .rounded, decoration: "⭐", primaryHex: "#FFCF5C", secondaryHex: "#FFF0B8", backgroundHex: "#FFFCF2", glass: false, gradient: false, animation: true, borderWidth: 0, category: LocalizedText(zhHans: "少女萌系", en: "Sweet")),
        BubbleDesign(id: "anime", name: LocalizedText(zhHans: "樱色角色配色", en: "Sakura palette"), shape: .rounded, decoration: "🌸", primaryHex: "#FF9EC7", secondaryHex: "#FFE3F0", backgroundHex: "#FFF7FB", glass: false, gradient: true, animation: false, borderWidth: 0, category: LocalizedText(zhHans: "动漫风格", en: "Anime")),
        BubbleDesign(id: "couple", name: LocalizedText(zhHans: "情侣配对", en: "Pair bubble"), shape: .rounded, decoration: "💞", primaryHex: "#FF8FA8", secondaryHex: "#B6C8FF", backgroundHex: "#F8F7FF", glass: false, gradient: true, animation: true, borderWidth: 0, category: LocalizedText(zhHans: "动漫风格", en: "Anime")),
        BubbleDesign(id: "pixel", name: LocalizedText(zhHans: "像素气泡", en: "Pixel bubble"), shape: .pixel, decoration: "👾", primaryHex: "#66D17A", secondaryHex: "#C9F2D0", backgroundHex: "#F3FFF5", glass: false, gradient: false, animation: false, borderWidth: 0, category: LocalizedText(zhHans: "特殊创意", en: "Creative")),
        BubbleDesign(id: "doodle", name: LocalizedText(zhHans: "手绘涂鸦", en: "Doodle bubble"), shape: .doodle, decoration: "✏️", primaryHex: "#E6A15C", secondaryHex: "#FFE4C4", backgroundHex: "#FFFBF4", glass: false, gradient: false, animation: false, borderWidth: 2, category: LocalizedText(zhHans: "特殊创意", en: "Creative")),
        BubbleDesign(id: "neon", name: LocalizedText(zhHans: "赛博霓虹", en: "Cyber neon"), shape: .neon, decoration: "⚡", primaryHex: "#5BE7FF", secondaryHex: "#B98CFF", backgroundHex: "#0B1020", glass: false, gradient: false, animation: true, borderWidth: 2, category: LocalizedText(zhHans: "特殊创意", en: "Creative")),
        BubbleDesign(id: "film", name: LocalizedText(zhHans: "复古胶片", en: "Retro film"), shape: .film, decoration: "🎞️", primaryHex: "#8C6A4A", secondaryHex: "#E6D3B3", backgroundHex: "#F6EFE3", glass: false, gradient: false, animation: false, borderWidth: 1, category: LocalizedText(zhHans: "特殊创意", en: "Creative")),
        BubbleDesign(id: "douyin-neon", name: LocalizedText(zhHans: "抖音霓虹", en: "Douyin neon"), shape: .neon, decoration: "🎵", primaryHex: "#FE2C55", secondaryHex: "#25F4EE", backgroundHex: "#080B12", glass: false, gradient: true, animation: true, borderWidth: 2, category: LocalizedText(zhHans: "抖音风格", en: "Douyin")),
        BubbleDesign(id: "douyin-pulse", name: LocalizedText(zhHans: "音浪气泡", en: "Soundwave bubble"), shape: .rounded, decoration: "🎶", primaryHex: "#25F4EE", secondaryHex: "#FE2C55", backgroundHex: "#0B1018", glass: false, gradient: true, animation: true, borderWidth: 1.5, category: LocalizedText(zhHans: "抖音风格", en: "Douyin")),
        BubbleDesign(id: "douyin-film", name: LocalizedText(zhHans: "流光胶片", en: "Neon film"), shape: .film, decoration: "🎬", primaryHex: "#7B5CFF", secondaryHex: "#FE2C55", backgroundHex: "#0D0A1A", glass: false, gradient: true, animation: true, borderWidth: 1, category: LocalizedText(zhHans: "抖音风格", en: "Douyin")),
        BubbleDesign(id: "douyin-pixel", name: LocalizedText(zhHans: "抖动像素", en: "Glitch pixel"), shape: .pixel, decoration: "⚡", primaryHex: "#25F4EE", secondaryHex: "#FFD84D", backgroundHex: "#0A0F18", glass: false, gradient: false, animation: true, borderWidth: 2, category: LocalizedText(zhHans: "抖音风格", en: "Douyin")),
        BubbleDesign(id: "douyin-clear", name: LocalizedText(zhHans: "短视频透明", en: "Video glass"), shape: .glass, decoration: "🎧", primaryHex: "#FF9EC7", secondaryHex: "#8BE9FF", backgroundHex: "#0C1220", glass: true, gradient: true, animation: true, borderWidth: 1, category: LocalizedText(zhHans: "抖音风格", en: "Douyin"))
    ]

    private static let wechatIDs: Set<String> = ["glass", "frosted", "gradient", "cloud", "cloudsweet", "star", "film"]
    private static let qqIDs: Set<String> = ["cat", "bear", "bunny", "duck", "bow", "heart", "anime", "couple", "pixel", "doodle", "neon"]

    /// Each app gets its own built-in bubble family; QQ/WeChat never receive
    /// the Douyin neon set and vice versa.
    static func designs(for channel: SocialChannel) -> [BubbleDesign] {
        switch channel {
        case .douyin: return all.filter { $0.id.hasPrefix("douyin-") }
        case .qq: return all.filter { qqIDs.contains($0.id) }
        default: return all.filter { wechatIDs.contains($0.id) }
        }
    }

    static func random(for channel: SocialChannel) -> BubbleDesign {
        designs(for: channel).randomElement() ?? all[0]
    }

    private static func layeredDecorations(for id: String) -> [BubbleDecoration] {
        func d(_ symbol: String, _ anchor: BubbleDecorationAnchor, scale: Double = 1, rotation: Double = 0, opacity: Double = 1, inside: Bool = false) -> BubbleDecoration {
            BubbleDecoration(symbol: symbol, anchor: anchor, scale: scale, rotation: rotation, opacity: opacity, inside: inside)
        }
        switch id {
        case "cat": return [d("🌸", .topLeading, rotation: -18), d("🍃", .topTrailing, rotation: 22), d("🐱", .bottomTrailing, scale: 1.15)]
        case "bear": return [d("🎀", .topLeading), d("🍃", .topTrailing), d("🐻", .bottomTrailing, scale: 1.15)]
        case "bunny": return [d("🌸", .topLeading, rotation: -12), d("🎀", .topTrailing, rotation: 16), d("🐰", .bottomTrailing, scale: 1.2), d("✨", .bottomLeading, scale: 0.8, opacity: 0.8)]
        case "duck": return [d("🌼", .topLeading), d("🍃", .topTrailing), d("🐥", .bottomTrailing, scale: 1.15)]
        case "cloud": return [d("🍃", .topLeading), d("✨", .topTrailing), d("☁️", .bottomLeading, scale: 1.1)]
        case "glass": return [d("✨", .topLeading), d("🍃", .topTrailing), d("💧", .bottomTrailing, scale: 0.9)]
        case "frosted": return [d("✨", .topLeading), d("❄️", .topTrailing, rotation: 18), d("🍃", .bottomLeading)]
        case "gradient": return [d("✨", .topLeading), d("🍃", .topTrailing), d("💗", .bottomTrailing, scale: 0.9)]
        case "bow": return [d("🎀", .topLeading, rotation: -12), d("🌸", .topTrailing), d("💗", .bottomTrailing, scale: 0.95)]
        case "heart": return [d("🌸", .topLeading), d("✨", .topTrailing), d("💗", .bottomTrailing, scale: 1.1)]
        case "cloudsweet": return [d("🌸", .topLeading), d("☁️", .topTrailing), d("💗", .bottomTrailing, scale: 1.05)]
        case "star": return [d("🌙", .topLeading), d("⭐", .topTrailing, rotation: 12), d("✨", .bottomTrailing, scale: 0.9), d("✨", .bottomLeading, scale: 0.6, opacity: 0.5, inside: true)]
        case "anime": return [d("🌸", .topLeading, rotation: -20), d("🍃", .topTrailing, rotation: 20), d("✨", .bottomTrailing, scale: 0.8), d("🌸", .center, scale: 1.5, opacity: 0.18, inside: true)]
        case "couple": return [d("💞", .topLeading), d("💗", .topTrailing), d("🍃", .bottomLeading), d("✨", .bottomTrailing, scale: 0.9)]
        case "pixel": return [d("✨", .topLeading), d("🍃", .topTrailing), d("👾", .bottomTrailing, scale: 1.1)]
        case "doodle": return [d("🌼", .topLeading), d("🍃", .topTrailing), d("✏️", .bottomTrailing, scale: 1.1)]
        case "neon": return [d("⚡", .topTrailing, rotation: 8), d("✨", .topLeading, scale: 0.95), d("🌙", .bottomLeading, scale: 0.85)]
        case "film": return [d("⭐", .topLeading), d("✨", .topTrailing), d("🎞️", .bottomTrailing, scale: 1.05)]
        case "douyin-neon": return [d("🎵", .topLeading, rotation: -12), d("⚡", .bottomTrailing, scale: 0.9), d("✨", .topTrailing, scale: 0.7)]
        case "douyin-pulse": return [d("🎶", .topLeading, rotation: -10), d("🎵", .bottomTrailing, scale: 1.1), d("✨", .topTrailing, opacity: 0.75)]
        case "douyin-film": return [d("🎬", .topLeading), d("🎵", .bottomTrailing, scale: 0.9), d("✨", .bottomLeading, scale: 0.6)]
        case "douyin-pixel": return [d("⚡", .topTrailing), d("🎵", .bottomTrailing, scale: 0.95), d("✨", .topLeading, scale: 0.65)]
        case "douyin-clear": return [d("🎧", .topLeading), d("🎵", .topTrailing, scale: 0.8), d("✨", .bottomTrailing, scale: 0.7)]
        default: return []
        }
    }
    static func design(id: String) -> BubbleDesign? {
        all.first { $0.id == id }
    }

    static func random() -> BubbleDesign {
        all.randomElement() ?? all[0]
    }

    /// Builds an editable scheme from a design. No IPA, certificate or profile
    /// is consulted; the result is a local theme only.
    static func scheme(from design: BubbleDesign, channel: SocialChannel, language: AppLanguage) -> BeautyScheme {
        var scheme = BeautyScheme(name: design.name.value(for: language), channel: channel)
        scheme.style = .cute
        scheme.leftBubbleShape = design.shape
        scheme.rightBubbleShape = design.shape
        scheme.leftDecoration = design.decoration
        scheme.rightDecoration = design.decoration
        scheme.leftDecorations = layeredDecorations(for: design.id)
        scheme.rightDecorations = layeredDecorations(for: design.id)
        scheme.leftDecorationScale = 1.0
        scheme.rightDecorationScale = 1.0
        scheme.leftDecorationRotation = -12
        scheme.rightDecorationRotation = 12
        scheme.primaryHex = design.primaryHex
        scheme.secondaryHex = design.secondaryHex
        scheme.backgroundHex = design.backgroundHex
        scheme.bubbleHex = design.primaryHex
        scheme.leftBubbleHex = design.primaryHex
        scheme.rightBubbleHex = design.primaryHex
        scheme.glassMaterial = design.glass
        scheme.bubbleGradient = design.gradient
        scheme.bubbleAnimation = design.animation
        scheme.bubbleBorderWidth = design.borderWidth
        scheme.bubbleBorderHex = design.primaryHex
        scheme.bubbleShadow = true
        scheme.bubbleTextInset = 14
        scheme.bubbleImageInset = 18
        return scheme
    }
}

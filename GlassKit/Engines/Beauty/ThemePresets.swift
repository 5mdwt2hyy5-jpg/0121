import Foundation
import SwiftUI
import UIKit

/// Built-in, locally bundled theme presets. They are real configuration values,
/// not downloaded recommendations. Applying one creates a normal editable theme.
struct ThemePreset: Identifiable, Hashable {
    let id: String
    let style: ThemeStyle
    let name: LocalizedText
    let detail: LocalizedText
    let primaryHex: String
    let secondaryHex: String
    let backgroundHex: String
    let bubbleHex: String
    let fontHex: String
    let bubbleStyle: BubbleStyle
    let glassMaterial: Bool

    func scheme(channel: SocialChannel, language: AppLanguage = .system) -> BeautyScheme {
        var scheme = BeautyScheme(
            name: name.value(for: language),
            channel: channel,
            font: .system,
            accent: .sky,
            background: .pureWhite,
            cornerRadius: 22
        )
        scheme.style = style
        scheme.primaryHex = primaryHex
        scheme.secondaryHex = secondaryHex
        scheme.backgroundHex = backgroundHex
        scheme.bubbleHex = bubbleHex
        scheme.fontHex = fontHex
        scheme.bubbleStyle = bubbleStyle
        scheme.leftBubbleHex = bubbleHex
        scheme.rightBubbleHex = primaryHex
        scheme.leftBubbleStyle = bubbleStyle
        scheme.rightBubbleStyle = bubbleStyle
        scheme.glassMaterial = glassMaterial
        applyVisualLanguage(to: &scheme)
        return scheme
    }

    private func applyVisualLanguage(to scheme: inout BeautyScheme) {
        func d(_ symbol: String, _ anchor: BubbleDecorationAnchor, scale: Double = 1, rotation: Double = 0) -> BubbleDecoration {
            BubbleDecoration(symbol: symbol, anchor: anchor, scale: scale, rotation: rotation)
        }
        switch id {
        case "ios-native":
            scheme.backgroundHex = "#F2F2F7"
            scheme.leftBubbleHex = "#E5E5EA"
            scheme.rightBubbleHex = "#0A84FF"
            scheme.leftBubbleFontHex = "#1C1C1E"
            scheme.rightBubbleFontHex = "#FFFFFF"
            scheme.leftBubbleShape = .rounded
            scheme.rightBubbleShape = .rounded
            scheme.bubbleBorderWidth = 0
            scheme.bubbleShadow = false
            scheme.bubbleGradient = false
            scheme.bubbleAnimation = false
            scheme.leftDecorations = nil
            scheme.rightDecorations = nil
            scheme.cornerRadius = 18
        case "qq-cute":
            scheme.leftBubbleShape = .bunny
            scheme.rightBubbleShape = .cat
            scheme.leftBubbleHex = "#FFD1E3"
            scheme.rightBubbleHex = "#FF9EB5"
            scheme.leftBubbleFontHex = "#4A2431"
            scheme.rightBubbleFontHex = "#4A2431"
            scheme.leftDecorations = [d("🐰", .bottomTrailing, scale: 1.1), d("🌸", .topLeading, rotation: -18), d("🍃", .topTrailing, rotation: 20)]
            scheme.rightDecorations = [d("🐱", .bottomTrailing, scale: 1.1), d("🎀", .topLeading, rotation: -12), d("🌸", .topTrailing)]
            scheme.bubbleBorderWidth = 1.5
            scheme.bubbleBorderHex = "#FF6FA5"
            scheme.bubbleShadow = true
            scheme.bubbleAnimation = true
            scheme.bubbleGradient = false
            scheme.bubbleTextInset = 16
            scheme.cornerRadius = 24
        case "liquid-glass":
            scheme.leftBubbleShape = .glass
            scheme.rightBubbleShape = .glass
            scheme.leftBubbleHex = "#FFFFFF"
            scheme.rightBubbleHex = "#BFE9FF"
            scheme.leftBubbleFontHex = "#0B3C5D"
            scheme.rightBubbleFontHex = "#0B3C5D"
            scheme.leftDecorations = [d("✨", .topLeading, scale: 0.9), d("💧", .topTrailing, scale: 0.85), d("🫧", .bottomTrailing, scale: 0.9)]
            scheme.rightDecorations = [d("✨", .topTrailing, scale: 0.9), d("🫧", .bottomLeading, scale: 0.9)]
            scheme.glassMaterial = true
            scheme.bubbleGradient = true
            scheme.bubbleBorderWidth = 1.2
            scheme.bubbleBorderHex = "#FFFFFF"
            scheme.bubbleShadow = true
            scheme.bubbleAnimation = true
            scheme.cornerRadius = 28
        case "cute":
            scheme.leftBubbleShape = .cloud
            scheme.rightBubbleShape = .heart
            scheme.leftBubbleHex = "#FFE3EC"
            scheme.rightBubbleHex = "#FFC9D8"
            scheme.leftBubbleFontHex = "#5B2A38"
            scheme.rightBubbleFontHex = "#5B2A38"
            scheme.leftDecorations = [d("🌸", .topLeading, rotation: -16), d("💗", .bottomTrailing), d("⭐", .topTrailing, scale: 0.85)]
            scheme.rightDecorations = [d("🎀", .topLeading), d("✨", .topTrailing, scale: 0.85), d("🐻", .bottomTrailing, scale: 1.1)]
            scheme.bubbleGradient = true
            scheme.bubbleBorderWidth = 1
            scheme.bubbleBorderHex = "#FF9EB5"
            scheme.bubbleShadow = true
            scheme.bubbleAnimation = true
            scheme.bubbleTextInset = 15
            scheme.cornerRadius = 25
        case "anime":
            scheme.leftBubbleShape = .rounded
            scheme.rightBubbleShape = .heart
            scheme.leftBubbleHex = "#FF8E8E"
            scheme.rightBubbleHex = "#FFD166"
            scheme.leftBubbleFontHex = "#3A1F1F"
            scheme.rightBubbleFontHex = "#3A1F1F"
            scheme.leftDecorations = [d("🌸", .topLeading, rotation: -20), d("🍃", .topTrailing, rotation: 20), d("✨", .bottomTrailing, scale: 0.85)]
            scheme.rightDecorations = [d("💗", .topTrailing), d("⚡", .bottomLeading, scale: 0.85), d("🌸", .topLeading, scale: 0.85)]
            scheme.bubbleGradient = true
            scheme.bubbleBorderWidth = 1.2
            scheme.bubbleBorderHex = "#FF6B6B"
            scheme.bubbleShadow = true
            scheme.bubbleAnimation = true
            scheme.bubbleTextInset = 15
            scheme.cornerRadius = 22
        case "minimal":
            scheme.backgroundHex = "#FFFFFF"
            scheme.primaryHex = "#1C1C1E"
            scheme.secondaryHex = "#8E8E93"
            scheme.leftBubbleHex = "#E5E5EA"
            scheme.rightBubbleHex = "#FFFFFF"
            scheme.leftBubbleFontHex = "#1C1C1E"
            scheme.rightBubbleFontHex = "#1C1C1E"
            scheme.leftBubbleShape = .minimal
            scheme.rightBubbleShape = .minimal
            scheme.leftDecorations = nil
            scheme.rightDecorations = nil
            scheme.bubbleBorderWidth = 1
            scheme.bubbleBorderHex = "#1C1C1E"
            scheme.bubbleShadow = false
            scheme.bubbleGradient = false
            scheme.bubbleAnimation = false
            scheme.cornerRadius = 12
        default:
            break
        }
    }
}

enum ThemePresetCatalog {
    static let all: [ThemePreset] = [
        ThemePreset(
            id: "ios-native",
            style: .iosNative,
            name: LocalizedText(zhHans: "iOS 原生", en: "iOS native"),
            detail: LocalizedText(zhHans: "系统信息风格，标准气泡与分组背景。", en: "System Messages look with standard bubbles and grouped background."),
            primaryHex: "#0A84FF",
            secondaryHex: "#5AC8FA",
            backgroundHex: "#F2F2F7",
            bubbleHex: "#0A84FF",
            fontHex: "#1C1C1E",
            bubbleStyle: .rounded,
            glassMaterial: false
        ),
        ThemePreset(
            id: "qq-cute",
            style: .qqBubble,
            name: LocalizedText(zhHans: "QQ 可爱气泡", en: "QQ cute bubbles"),
            detail: LocalizedText(zhHans: "粉色胶囊气泡与糖果色背景。", en: "Pink capsule bubbles on a candy background."),
            primaryHex: "#FF6FA5",
            secondaryHex: "#FFD1E3",
            backgroundHex: "#FFF5F9",
            bubbleHex: "#FFB3CC",
            fontHex: "#4A2431",
            bubbleStyle: .capsule,
            glassMaterial: false
        ),
        ThemePreset(
            id: "liquid-glass",
            style: .liquidGlass,
            name: LocalizedText(zhHans: "Liquid Glass", en: "Liquid Glass"),
            detail: LocalizedText(zhHans: "半透明气泡与玻璃高光，适合浅色背景。", en: "Translucent bubbles with glass highlights for light backgrounds."),
            primaryHex: "#64D2FF",
            secondaryHex: "#BFE9FF",
            backgroundHex: "#EAF6FF",
            bubbleHex: "#FFFFFF",
            fontHex: "#0B3C5D",
            bubbleStyle: .capsule,
            glassMaterial: true
        ),
        ThemePreset(
            id: "cute",
            style: .cute,
            name: LocalizedText(zhHans: "可爱萌系", en: "Cute"),
            detail: LocalizedText(zhHans: "低饱和粉色、圆润气泡和柔和背景。", en: "Soft pink, rounded bubbles and a gentle background."),
            primaryHex: "#FF9EB5",
            secondaryHex: "#FFE3EC",
            backgroundHex: "#FFF9FB",
            bubbleHex: "#FFC9D8",
            fontHex: "#5B2A38",
            bubbleStyle: .capsule,
            glassMaterial: false
        ),
        ThemePreset(
            id: "anime",
            style: .anime,
            name: LocalizedText(zhHans: "动漫个性", en: "Anime"),
            detail: LocalizedText(zhHans: "高对比珊瑚色，适合角色配色主题。", en: "High-contrast coral palette for character themes."),
            primaryHex: "#FF6B6B",
            secondaryHex: "#FFD166",
            backgroundHex: "#FFF8F2",
            bubbleHex: "#FF8E8E",
            fontHex: "#3A1F1F",
            bubbleStyle: .rounded,
            glassMaterial: false
        ),
        ThemePreset(
            id: "minimal",
            style: .minimal,
            name: LocalizedText(zhHans: "极简高级", en: "Minimal"),
            detail: LocalizedText(zhHans: "黑白与低饱和，留白优先。", en: "Black, white and low saturation with generous whitespace."),
            primaryHex: "#1C1C1E",
            secondaryHex: "#8E8E93",
            backgroundHex: "#FFFFFF",
            bubbleHex: "#E5E5EA",
            fontHex: "#1C1C1E",
            bubbleStyle: .minimal,
            glassMaterial: false
        )
    ]
}

/// Deterministic theme generation from one image. It extracts a real palette
/// and can produce real bubble image assets; it is not an AI model and the UI
/// labels it as image-based generation.
enum ThemeImageGenerator {
    struct Variant: Identifiable {
        let id = UUID()
        let style: ThemeStyle
        let title: LocalizedText
        let primaryHex: String
        let secondaryHex: String
        let bubbleImage: Data?
    }

    static func variants(from image: UIImage) -> [Variant] {
        guard let palette = ImagePalette.palette(from: image) else { return [] }
        let primary = palette.primary
        let secondary = palette.secondary
        let uiPrimary = UIColor(Color(hex: primary) ?? Color.blue)
        let uiSecondary = UIColor(Color(hex: secondary) ?? Color.teal)

        return [
            Variant(
                style: .iosNative,
                title: LocalizedText(zhHans: "iOS 原生版", en: "iOS native"),
                primaryHex: primary,
                secondaryHex: secondary,
                bubbleImage: nil
            ),
            Variant(
                style: .qqBubble,
                title: LocalizedText(zhHans: "QQ 气泡版", en: "QQ bubbles"),
                primaryHex: primary,
                secondaryHex: secondary,
                bubbleImage: bubbleImage(primary: uiPrimary, secondary: uiSecondary)
            ),
            Variant(
                style: .liquidGlass,
                title: LocalizedText(zhHans: "Liquid Glass 版", en: "Liquid Glass"),
                primaryHex: primary,
                secondaryHex: secondary,
                bubbleImage: bubbleImage(primary: uiPrimary, secondary: uiSecondary, translucent: true)
            )
        ]
    }

    static func wallpaper(primary: UIColor, secondary: UIColor, size: CGSize = CGSize(width: 512, height: 1024)) -> Data? {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            let cg = context.cgContext
            let colors = [primary.withAlphaComponent(0.85).cgColor, secondary.withAlphaComponent(0.55).cgColor] as CFArray
            guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) else { return }
            cg.drawLinearGradient(
                gradient,
                start: .zero,
                end: CGPoint(x: size.width, y: size.height),
                options: []
            )
        }
        return image.jpegData(compressionQuality: 0.9)
    }
    static func bubbleImage(primary: UIColor, secondary: UIColor, translucent: Bool = false) -> Data? {
        let size = CGSize(width: 240, height: 120)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            let cg = context.cgContext
            let colors = [
                primary.withAlphaComponent(translucent ? 0.45 : 0.95).cgColor,
                secondary.withAlphaComponent(translucent ? 0.30 : 0.85).cgColor
            ] as CFArray
            guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) else { return }
            cg.addPath(UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 28).cgPath)
            cg.clip()
            cg.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
        }
        return image.pngData()
    }

    /// Builds an editable scheme for a chosen variant. When a bubble image is
    /// generated, the caller stores it and writes the returned asset id back.
    static func scheme(
        from variant: Variant,
        channel: SocialChannel,
        name: String
    ) -> BeautyScheme {
        var scheme = BeautyScheme(name: name, channel: channel)
        scheme.style = variant.style
        scheme.primaryHex = variant.primaryHex
        scheme.secondaryHex = variant.secondaryHex
        scheme.bubbleHex = variant.primaryHex
        scheme.leftBubbleHex = variant.primaryHex
        scheme.rightBubbleHex = variant.primaryHex
        scheme.leftBubbleStyle = variant.style == .liquidGlass ? .capsule : .rounded
        scheme.rightBubbleStyle = scheme.leftBubbleStyle
        scheme.glassMaterial = variant.style == .liquidGlass
        scheme.backgroundHex = "#F7F9FC"
        scheme.fontHex = "#1C1C1E"
        return scheme
    }
}

import Foundation
import SwiftUI
import UIKit

/// Built-in, locally bundled theme presets. They are real configuration values,
/// not downloaded recommendations. Applying one creates a normal editable theme.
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

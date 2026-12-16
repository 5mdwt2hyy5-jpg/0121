import UIKit
import SwiftUI

enum BubbleResourceSide: String, CaseIterable {
    case left
    case right

    var title: LocalizedText {
        switch self {
        case .left: LocalizedText(zhHans: "左气泡（接收）", en: "Left bubble (received)")
        case .right: LocalizedText(zhHans: "右气泡（发送）", en: "Right bubble (sent)")
        }
    }
}

struct BubbleResource: Sendable {
    let side: BubbleResourceSide
    let data: Data
    let pixelWidth: Int
    let pixelHeight: Int
}

/// Renders a background-only bubble PNG from a theme: no text, transparent
/// background, independent left/right colours, shapes and decorations. This is
/// a resource-generation step; it is not proof that a target app loads it.
@MainActor
enum BubbleResourceGenerator {
    static func generate(
        scheme: BeautyScheme,
        side: BubbleResourceSide,
        assetLibrary: AssetLibrary
    ) -> BubbleResource? {
        let imageID = side == .left ? scheme.leftBubbleImageID : scheme.rightBubbleImageID
        if let imageID,
           let asset = assetLibrary.asset(id: imageID),
           let image = assetLibrary.image(for: asset),
           let data = image.pngData() {
            return BubbleResource(side: side, data: data, pixelWidth: Int(image.size.width), pixelHeight: Int(image.size.height))
        }

        let size = CGSize(width: 240, height: 120)
        let format = UIGraphicsImageRendererFormat.default()
        format.opaque = false
        format.scale = 1
        let incoming = side == .left
        let tint = (incoming ? scheme.leftBubbleHex : scheme.rightBubbleHex)
            .flatMap(Color.init(hex:))
            ?? scheme.bubbleHex.flatMap(Color.init(hex:))
            ?? scheme.accent.color
        let fill = UIColor(tint)
        let shape = incoming ? scheme.leftBubbleShape : scheme.rightBubbleShape
        let radius: CGFloat
        switch shape {
        case .capsule: radius = size.height / 2
        case .minimal: radius = 8
        case .glass, .heart, .cloud, .cat, .bear, .bunny, .duck, .bow, .doodle, .neon, .film: radius = 24
        default: radius = 18
        }
        let borderWidth = CGFloat(scheme.bubbleBorderWidth ?? 0)
        let borderColor = UIColor(scheme.bubbleBorderHex.flatMap(Color.init(hex:)) ?? tint)
        let decorations = incoming ? (scheme.leftDecorations ?? []) : (scheme.rightDecorations ?? [])

        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            let cg = context.cgContext
            cg.clear(CGRect(origin: .zero, size: size))
            let rect = CGRect(x: 6, y: 6, width: size.width - 12, height: size.height - 12)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: radius)
            cg.saveGState()
            if scheme.bubbleShadow == true {
                cg.setShadow(offset: CGSize(width: 0, height: 3), blur: 6, color: UIColor.black.withAlphaComponent(0.18).cgColor)
            }
            fill.setFill()
            path.fill()
            cg.restoreGState()
            if scheme.bubbleGradient == true, let second = scheme.secondaryHex.flatMap(Color.init(hex:)) {
                cg.saveGState()
                path.addClip()
                let colors = [fill.cgColor, UIColor(second).withAlphaComponent(0.65).cgColor] as CFArray
                if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
                    cg.drawLinearGradient(gradient, start: CGPoint(x: rect.minX, y: rect.minY), end: CGPoint(x: rect.maxX, y: rect.maxY), options: [])
                }
                cg.restoreGState()
            }
            if borderWidth > 0 {
                borderColor.setStroke()
                path.lineWidth = borderWidth
                path.stroke()
            }
            // Decorations are added as emoji/image layers; the centre remains
            // empty so the target app can draw message text over the resource.
            for decoration in decorations {
                let point = anchorPoint(decoration.anchor, in: rect)
                let fontSize = max(14, min(34, 22 * CGFloat(decoration.scale)))
                if let assetID = decoration.assetID,
                   let asset = assetLibrary.asset(id: assetID),
                   let image = assetLibrary.image(for: asset) {
                    let imageSize = CGSize(width: fontSize * 1.3, height: fontSize * 1.3)
                    let drawRect = CGRect(x: point.x - imageSize.width / 2, y: point.y - imageSize.height / 2, width: imageSize.width, height: imageSize.height)
                    cg.saveGState()
                    cg.translateBy(x: point.x, y: point.y)
                    if decoration.rotation != 0 { cg.rotate(by: CGFloat(decoration.rotation) * .pi / 180) }
                    if decoration.mirrored { cg.scaleBy(x: -1, y: 1) }
                    image.draw(in: drawRect, blendMode: .normal, alpha: CGFloat(decoration.opacity))
                    cg.restoreGState()
                } else if let symbol = decoration.symbol, !symbol.isEmpty {
                    let attributes: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: fontSize),
                        .foregroundColor: UIColor.white.withAlphaComponent(CGFloat(decoration.opacity))
                    ]
                    let text = symbol as NSString
                    let textSize = text.size(withAttributes: attributes)
                    let drawPoint = CGPoint(x: point.x - textSize.width / 2, y: point.y - textSize.height / 2)
                    text.draw(at: drawPoint, withAttributes: attributes)
                }
            }
        }
        guard let data = image.pngData() else { return nil }
        return BubbleResource(side: side, data: data, pixelWidth: Int(size.width), pixelHeight: Int(size.height))
    }

    private static func anchorPoint(_ anchor: BubbleDecorationAnchor, in rect: CGRect) -> CGPoint {
        switch anchor {
        case .topLeading: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.minY + rect.height * 0.16)
        case .top: CGPoint(x: rect.midX, y: rect.minY + 4)
        case .topTrailing: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.minY + rect.height * 0.16)
        case .leading: CGPoint(x: rect.minX + 4, y: rect.midY)
        case .center: CGPoint(x: rect.midX, y: rect.midY)
        case .trailing: CGPoint(x: rect.maxX - 4, y: rect.midY)
        case .bottomLeading: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.maxY - rect.height * 0.16)
        case .bottom: CGPoint(x: rect.midX, y: rect.maxY - 4)
        case .bottomTrailing: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.maxY - rect.height * 0.16)
        case .free:
            CGPoint(x: rect.midX, y: rect.midY)
        }
    }
}

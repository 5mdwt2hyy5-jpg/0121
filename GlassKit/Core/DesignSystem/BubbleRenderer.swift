import SwiftUI
import UIKit

/// Standalone bubble renderer. It only needs a theme scheme and text; it never
/// reads IPA files, certificates, provisioning profiles or plugins.
struct BubbleRenderer: View {
    @Environment(AppContainer.self) private var container
    let text: String
    let scheme: BeautyScheme
    let incoming: Bool
    var animate: Bool = false
    var scale: CGFloat = 1.0

    @State private var breathing = false

    private var primary: Color {
        scheme.primaryHex.flatMap(Color.init(hex:)) ?? scheme.accent.color
    }

    private var secondaryColor: Color {
        scheme.secondaryHex.flatMap(Color.init(hex:)) ?? primary.opacity(0.65)
    }

    private var background: Color {
        scheme.backgroundHex.flatMap(Color.init(hex:)) ?? scheme.background.color
    }

    private var incomingColor: Color {
        scheme.leftBubbleHex.flatMap(Color.init(hex:)) ?? scheme.bubbleHex.flatMap(Color.init(hex:)) ?? primary
    }

    private var outgoingColor: Color {
        scheme.rightBubbleHex.flatMap(Color.init(hex:)) ?? scheme.bubbleHex.flatMap(Color.init(hex:)) ?? primary
    }

    private var textColor: Color {
        let sideHex = incoming ? scheme.leftBubbleFontHex : scheme.rightBubbleFontHex
        return sideHex.flatMap(Color.init(hex:)) ?? scheme.fontHex.flatMap(Color.init(hex:)) ?? GlassTheme.Palette.textPrimary
    }

    private var bubbleColor: Color { incoming ? incomingColor : outgoingColor }

    private var shape: BubbleShape {
        if let value = incoming ? scheme.leftBubbleShape : scheme.rightBubbleShape {
            return value
        }
        let legacy = incoming ? scheme.leftBubbleStyle : scheme.rightBubbleStyle
        switch legacy {
        case .capsule: return .capsule
        case .minimal: return .minimal
        default: return .rounded
        }
    }

    private var decoration: String? {
        incoming ? scheme.leftDecoration : scheme.rightDecoration
    }

    private var decorationScale: CGFloat {
        CGFloat(incoming ? (scheme.leftDecorationScale ?? 1.0) : (scheme.rightDecorationScale ?? 1.0))
    }

    private var decorationRotation: Double {
        incoming ? (scheme.leftDecorationRotation ?? 0) : (scheme.rightDecorationRotation ?? 0)
    }

    private var borderWidth: CGFloat { CGFloat(scheme.bubbleBorderWidth ?? 0) }

    private var borderColor: Color {
        scheme.bubbleBorderHex.flatMap(Color.init(hex:)) ?? primary
    }

    private var textInset: CGFloat {
        CGFloat(scheme.bubbleTextInset ?? 12)
    }

    private var decorationLayers: [BubbleDecoration] {
        let explicit = (incoming ? scheme.leftDecorations : scheme.rightDecorations) ?? []
        if !explicit.isEmpty {
            return explicit.sorted { $0.layer < $1.layer }
        }
        if let decoration, !decoration.isEmpty {
            return [BubbleDecoration(
                symbol: decoration,
                anchor: incoming ? .bottomLeading : .bottomTrailing,
                scale: decorationScale,
                rotation: decorationRotation
            )]
        }
        return []
    }

    private var imageBubble: UIImage? {
        let id = incoming ? scheme.leftBubbleImageID : scheme.rightBubbleImageID
        return id.flatMap { container.assetLibrary.asset(id: $0) }.flatMap { container.assetLibrary.image(for: $0) }
    }

    var body: some View {
        content
            .scaleEffect(scale * (breathing ? 1.012 : 1.0))
            .offset(y: breathing ? -1 : 1)
            .onAppear {
                guard animate, scheme.bubbleAnimation == true else { return }
                withAnimation(.easeInOut(duration: 1.7).repeatForever(autoreverses: true)) {
                    breathing = true
                }
            }
    }

    private var content: some View {
        Text(text)
            .font(.system(size: 13 * scheme.fontScale, design: scheme.font.design))
            .foregroundStyle(textColor)
            .lineLimit(nil)
            .padding(.horizontal, textInset)
            .padding(.vertical, 8)
            .background { ZStack { bubbleBackground; decorationLayer(inside: true) } }
            .overlay { decorationLayer(inside: false) }
            .overlay { shapeOverlay }
            .shadow(
                color: scheme.bubbleShadow == true ? Color.black.opacity(0.18) : .clear,
                radius: scheme.bubbleShadow == true ? 8 : 0,
                x: 0,
                y: scheme.bubbleShadow == true ? 4 : 0
            )
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var bubbleBackground: some View {
        if let imageBubble {
            let inset = CGFloat(scheme.bubbleImageInset ?? 18)
            Image(uiImage: imageBubble)
                .resizable(capInsets: EdgeInsets(top: inset, leading: inset, bottom: inset, trailing: inset), resizingMode: .stretch)
                .clipShape(anyShape)
        } else if shape == .glass || scheme.glassMaterial == true {
            ZStack {
                anyShape.fill(.ultraThinMaterial)
                anyShape.fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.38),
                            Color.white.opacity(0.06),
                            primary.opacity(0.18)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                GeometryReader { geo in
                    Capsule()
                        .fill(Color.white.opacity(0.34))
                        .frame(width: geo.size.width * 0.55, height: max(4, geo.size.height * 0.16))
                        .blur(radius: 6)
                        .offset(x: geo.size.width * 0.10, y: geo.size.height * 0.10)
                }
                .clipShape(anyShape)
            }
        } else if scheme.bubbleGradient == true {
            anyShape.fill(
                LinearGradient(
                    colors: [bubbleColor, secondaryColor],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        } else if shape == .neon {
            anyShape.fill(Color.black.opacity(0.88))
        } else if shape == .film {
            anyShape.fill(Color(red: 0.92, green: 0.86, blue: 0.72))
        } else {
            anyShape.fill(bubbleColor.opacity(0.85 * (scheme.opacity ?? 1.0)))
        }
    }

    @ViewBuilder
    private var shapeOverlay: some View {
        switch shape {
        case .neon:
            anyShape.stroke(borderColor, lineWidth: 2)
                .shadow(color: borderColor.opacity(0.9), radius: 8)
        case .glass:
            anyShape.stroke(
                LinearGradient(
                    colors: [Color.white.opacity(0.95), Color.white.opacity(0.18), primary.opacity(0.45)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: max(1, borderWidth)
            )
        case .doodle:
            anyShape.stroke(borderColor, style: StrokeStyle(lineWidth: max(1.5, borderWidth), dash: [6, 4]))
        case .film:
            anyShape.stroke(Color.black.opacity(0.55), lineWidth: max(1, borderWidth))
                .overlay(
                    HStack(spacing: 6) {
                        ForEach(0..<5, id: \.self) { _ in
                            Circle().fill(Color.black.opacity(0.25)).frame(width: 4, height: 4)
                        }
                    }
                    .padding(.horizontal, 8),
                    alignment: .bottom
                )
        default:
            if borderWidth > 0 {
                anyShape.stroke(borderColor.opacity(0.75), lineWidth: borderWidth)
            }
        }
    }

    @ViewBuilder
    private func decorationLayer(inside: Bool) -> some View {
        let layers = decorationLayers.filter { $0.inside == inside }
        if !layers.isEmpty {
            GeometryReader { geo in
                ZStack {
                    ForEach(layers) { item in
                        decorationView(item)
                            .scaleEffect(item.scale)
                            .rotationEffect(.degrees(item.rotation))
                            .scaleEffect(x: item.mirrored ? -1 : 1, y: 1)
                            .opacity(item.opacity * (breathing && animate && scheme.bubbleAnimation == true ? 0.88 : 1.0))
                            .position(position(for: item, in: geo.size))
                    }
                }
            }
            .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private func decorationView(_ item: BubbleDecoration) -> some View {
        if let assetID = item.assetID,
           let asset = container.assetLibrary.asset(id: assetID),
           let image = container.assetLibrary.image(for: asset) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
        } else if let symbol = item.symbol, !symbol.isEmpty {
            Text(symbol)
                .font(.system(size: 22))
        }
    }

    private func position(for item: BubbleDecoration, in size: CGSize) -> CGPoint {
        let x: CGFloat
        let y: CGFloat
        switch item.anchor {
        case .topLeading: x = size.width * 0.08; y = size.height * 0.08
        case .top: x = size.width * 0.5; y = size.height * 0.02
        case .topTrailing: x = size.width * 0.92; y = size.height * 0.08
        case .leading: x = size.width * 0.02; y = size.height * 0.5
        case .center: x = size.width * 0.5; y = size.height * 0.5
        case .trailing: x = size.width * 0.98; y = size.height * 0.5
        case .bottomLeading: x = size.width * 0.08; y = size.height * 0.92
        case .bottom: x = size.width * 0.5; y = size.height * 0.98
        case .bottomTrailing: x = size.width * 0.92; y = size.height * 0.92
        case .free: x = size.width * 0.5; y = size.height * 0.5
        }
        return CGPoint(x: x + item.offsetX, y: y + item.offsetY)
    }

    private var anyShape: AnyShape {
        switch shape {
        case .rounded: AnyShape(RoundedRectangle(cornerRadius: max(8, 18), style: .continuous))
        case .capsule: AnyShape(Capsule())
        case .minimal: AnyShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        case .glass: AnyShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        case .cloud: AnyShape(CloudBubbleShape())
        case .heart: AnyShape(HeartBubbleShape())
        case .cat, .bear, .bunny, .duck, .bow: AnyShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        case .pixel: AnyShape(PixelBubbleShape())
        case .doodle, .neon, .film: AnyShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}

// MARK: - Original vector shapes

struct CloudBubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.addRoundedRect(in: CGRect(x: 0, y: h * 0.28, width: w, height: h * 0.72), cornerSize: CGSize(width: h * 0.34, height: h * 0.34))
        path.addEllipse(in: CGRect(x: w * 0.10, y: h * 0.02, width: w * 0.36, height: h * 0.60))
        path.addEllipse(in: CGRect(x: w * 0.36, y: 0, width: w * 0.34, height: h * 0.52))
        path.addEllipse(in: CGRect(x: w * 0.60, y: h * 0.12, width: w * 0.30, height: h * 0.48))
        return path
    }
}

struct HeartBubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.5, y: h * 0.94))
        path.addCurve(to: CGPoint(x: 0, y: h * 0.34),
                      control1: CGPoint(x: w * 0.18, y: h * 0.72),
                      control2: CGPoint(x: 0, y: h * 0.58))
        path.addCurve(to: CGPoint(x: w * 0.5, y: h * 0.22),
                      control1: CGPoint(x: 0, y: h * 0.05),
                      control2: CGPoint(x: w * 0.30, y: h * 0.02))
        path.addCurve(to: CGPoint(x: w, y: h * 0.34),
                      control1: CGPoint(x: w * 0.70, y: h * 0.02),
                      control2: CGPoint(x: w, y: h * 0.05))
        path.addCurve(to: CGPoint(x: w * 0.5, y: h * 0.94),
                      control1: CGPoint(x: w, y: h * 0.58),
                      control2: CGPoint(x: w * 0.82, y: h * 0.72))
        path.closeSubpath()
        return path
    }
}

struct PixelBubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let unit = max(4, min(rect.width, rect.height) * 0.12)
        var path = Path()
        let x0 = rect.minX
        let y0 = rect.minY
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: x0 + unit, y: y0))
        path.addLine(to: CGPoint(x: x0 + w - unit, y: y0))
        path.addLine(to: CGPoint(x: x0 + w - unit, y: y0 + unit))
        path.addLine(to: CGPoint(x: x0 + w, y: y0 + unit))
        path.addLine(to: CGPoint(x: x0 + w, y: y0 + h - unit))
        path.addLine(to: CGPoint(x: x0 + w - unit, y: y0 + h - unit))
        path.addLine(to: CGPoint(x: x0 + w - unit, y: y0 + h))
        path.addLine(to: CGPoint(x: x0 + unit, y: y0 + h))
        path.addLine(to: CGPoint(x: x0 + unit, y: y0 + h - unit))
        path.addLine(to: CGPoint(x: x0, y: y0 + h - unit))
        path.addLine(to: CGPoint(x: x0, y: y0 + unit))
        path.addLine(to: CGPoint(x: x0 + unit, y: y0 + unit))
        path.closeSubpath()
        return path
    }
}

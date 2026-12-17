import UIKit
import Vision
import CoreImage
import SwiftUI

/// One local analysis result for a bubble theme. The score is a measured
/// palette/subject match, not a promised pixel-perfect similarity.
struct ReferenceBubbleAnalysis: Identifiable {
    let id = UUID()
    let scheme: BeautyScheme
    let score: Int
    let method: String
    let palette: [String]
    let cutoutAvailable: Bool
    let note: String
}

enum ReferenceBubbleError: LocalizedError {
    case unreadableImage
    case analysisFailed

    var errorDescription: String? {
        switch self {
        case .unreadableImage: "无法读取这张图片。"
        case .analysisFailed: "本地图像分析失败，请换一张更清晰的参考图。"
        }
    }
}

@MainActor
enum ReferenceBubbleAnalyzer {
    static func analyze(
        image: UIImage,
        sourceName: String,
        channel: SocialChannel,
        language: AppLanguage,
        assetLibrary: AssetLibrary
    ) throws -> ReferenceBubbleAnalysis {
        guard let normalized = normalizedImage(image), let cgImage = normalized.cgImage else {
            throw ReferenceBubbleError.unreadableImage
        }

        let isDouyin = channel == .douyin
        let samples = samplePixels(cgImage)
        guard !samples.all.isEmpty else { throw ReferenceBubbleError.analysisFailed }

        let background = averageColor(samples.corner)
        let center = averageColor(samples.center)
        let paletteColors = dominantColors(samples.all, count: 4)
        let palette = paletteColors.map(\.hex)

        // Real on-device subject extraction. If Vision has no foreground
        // instance, the analysis still works with colours only.
        var cutout: UIImage?
        var cutoutAvailable = false
        if #available(iOS 17.0, *) {
            if let masked = extractForeground(from: cgImage) {
                cutout = masked
                cutoutAvailable = true
            }
        }

        let primary = paletteColors.first(where: { $0.distance(to: background) > 70 }) ?? center
        let secondary = paletteColors.first(where: { $0.distance(to: primary) > 45 }) ?? center
        let border = paletteColors.first(where: { $0.distance(to: background) > 50 }) ?? primary
        let gradient = center.distance(to: averageColor(samples.top)) > 55 || center.distance(to: averageColor(samples.bottom)) > 55

        var scheme = BeautyScheme(name: "参考图主题", channel: channel)
        scheme.style = .iosNative
        scheme.primaryHex = primary.hex
        scheme.secondaryHex = secondary.hex
        scheme.backgroundHex = background.hex
        scheme.bubbleHex = center.hex
        scheme.leftBubbleHex = center.hex
        scheme.rightBubbleHex = center.hex
        scheme.navigationHex = primary.hex
        scheme.leftBubbleShape = .rounded
        scheme.rightBubbleShape = .rounded
        scheme.bubbleGradient = gradient
        scheme.bubbleBorderWidth = 1.5
        scheme.bubbleBorderHex = border.hex
        scheme.bubbleShadow = true
        scheme.bubbleAnimation = false
        scheme.bubbleTextInset = 14
        scheme.bubbleImageInset = 18

        var decorations: [BubbleDecoration] = []
        if let cutout, let data = cutout.pngData(),
           let asset = try? assetLibrary.importImage(
            data: data,
            kind: .sticker,
            originalName: "\(sourceName)-主体",
            preservingAlpha: true
           ) {
            decorations.append(BubbleDecoration(assetID: asset.id, anchor: .bottomTrailing, scale: 1.1))
        }
        // Suggest only decorations implied by the sampled palette. They remain
        // editable and are marked as suggestions.
        if paletteColors.contains(where: { $0.isPinkish }) {
            decorations.append(BubbleDecoration(symbol: "🌸", anchor: .topLeading, rotation: -15))
        }
        if paletteColors.contains(where: { $0.isGreenish }) {
            decorations.append(BubbleDecoration(symbol: "🍃", anchor: .topTrailing, rotation: 20))
        }
        if paletteColors.contains(where: { $0.isBluish }) {
            decorations.append(BubbleDecoration(symbol: "✨", anchor: .topTrailing, scale: 0.85))
        }
        scheme.leftDecorations = decorations.isEmpty ? nil : decorations
        scheme.rightDecorations = decorations.isEmpty ? nil : decorations

        let generatedColors = [background, center, primary, secondary]
        let score = paletteSimilarity(paletteColors, generated: generatedColors)
        let method = cutoutAvailable
            ? "Vision 前景抠图 + 本地颜色聚类"
            : "本地颜色聚类（未检测到可抠主体）"
        let note = isDouyin
            ? "抖音不使用聊天气泡；该结果只保留配色与主体素材，可用于抖音的底栏/图标配色参考。"
            : "分数是颜色与主体的本地近似匹配度，不是逐像素相似度，也不保证 90 分；可在编辑器中继续调整。"

        return ReferenceBubbleAnalysis(
            scheme: scheme,
            score: score,
            method: method,
            palette: palette,
            cutoutAvailable: cutoutAvailable,
            note: note
        )
    }

    // MARK: - Vision

    @available(iOS 17.0, *)
    private static func extractForeground(from cgImage: CGImage) -> UIImage? {
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        do {
            try handler.perform([request])
            guard let observation = request.results?.first else { return nil }
            let buffer = try observation.generateMaskedImage(
                ofInstances: observation.allInstances,
                from: handler,
                croppedToInstancesExtent: true
            )
            let ciImage = CIImage(cvPixelBuffer: buffer)
            guard let output = CIContext().createCGImage(ciImage, from: ciImage.extent) else { return nil }
            return UIImage(cgImage: output)
        } catch {
            return nil
        }
    }

    // MARK: - Pixels

    private struct PixelSample {
        let all: [RGB]
        let corner: [RGB]
        let center: [RGB]
        let top: [RGB]
        let bottom: [RGB]
    }

    private static func normalizedImage(_ image: UIImage) -> UIImage? {
        let maxSide: CGFloat = 1024
        let scale = min(1, maxSide / max(image.size.width, image.size.height))
        let size = CGSize(width: max(1, image.size.width * scale), height: max(1, image.size.height * scale))
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }

    private static func samplePixels(_ cgImage: CGImage) -> PixelSample {
        let width = 32
        let height = 32
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: &pixels,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return PixelSample(all: [], corner: [], center: [], top: [], bottom: [])
        }
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

        func pixel(_ x: Int, _ y: Int) -> RGB? {
            let index = (y * width + x) * 4
            let alpha = Int(pixels[index + 3])
            guard alpha > 20 else { return nil }
            return RGB(
                r: Int(pixels[index]) * 255 / max(alpha, 1),
                g: Int(pixels[index + 1]) * 255 / max(alpha, 1),
                b: Int(pixels[index + 2]) * 255 / max(alpha, 1)
            )
        }

        var all: [RGB] = []
        var corner: [RGB] = []
        var center: [RGB] = []
        var top: [RGB] = []
        var bottom: [RGB] = []
        for y in 0..<height {
            for x in 0..<width {
                guard let color = pixel(x, y) else { continue }
                all.append(color)
                if (x < 5 || x > 26) && (y < 5 || y > 26) { corner.append(color) }
                if x > 9 && x < 23 && y > 9 && y < 23 { center.append(color) }
                if y < 8 { top.append(color) }
                if y > 23 { bottom.append(color) }
            }
        }
        return PixelSample(all: all, corner: corner, center: center, top: top, bottom: bottom)
    }

    private struct RGB {
        let r: Int
        let g: Int
        let b: Int

        var hex: String {
            String(format: "#%02X%02X%02X", min(255, max(0, r)), min(255, max(0, g)), min(255, max(0, b)))
        }

        func distance(to other: RGB) -> Double {
            let dr = Double(r - other.r)
            let dg = Double(g - other.g)
            let db = Double(b - other.b)
            return sqrt(dr * dr + dg * dg + db * db)
        }

        var isPinkish: Bool { r > 165 && b > 100 && g < r - 20 }
        var isGreenish: Bool { g > 110 && g > r + 10 }
        var isBluish: Bool { b > 130 && b > r + 20 }
    }

    private static func averageColor(_ colors: [RGB]) -> RGB {
        guard !colors.isEmpty else { return RGB(r: 127, g: 127, b: 127) }
        let count = Double(colors.count)
        let r = Int(Double(colors.reduce(0) { $0 + $1.r }) / count)
        let g = Int(Double(colors.reduce(0) { $0 + $1.g }) / count)
        let b = Int(Double(colors.reduce(0) { $0 + $1.b }) / count)
        return RGB(r: r, g: g, b: b)
    }

    private static func dominantColors(_ colors: [RGB], count: Int) -> [RGB] {
        var buckets: [String: [RGB]] = [:]
        for color in colors {
            let key = "\(color.r / 32)-\(color.g / 32)-\(color.b / 32)"
            buckets[key, default: []].append(color)
        }
        let sorted = buckets.values.sorted { $0.count > $1.count }
        return sorted.prefix(count).map { averageColor($0) }
    }

    private static func paletteSimilarity(_ reference: [RGB], generated: [RGB]) -> Int {
        guard !reference.isEmpty, !generated.isEmpty else { return 0 }
        var total = 0.0
        for color in reference {
            let nearest = generated.map { color.distance(to: $0) }.min() ?? 441.67
            total += nearest
        }
        let average = total / Double(reference.count)
        let score = max(0, 100 - Int(average / 441.67 * 100))
        return score
    }
}

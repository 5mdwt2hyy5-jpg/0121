import CoreImage
import SwiftUI
import UIKit

extension Color {
    /// Accepts `#RRGGBB`, `RRGGBB`, `#AARRGGBB` and `AARRGGBB`.
    init?(hex: String) {
        var value = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if value.hasPrefix("#") { value.removeFirst() }

        guard value.count == 6 || value.count == 8,
              let number = UInt64(value, radix: 16) else { return nil }

        let r, g, b, a: Double
        if value.count == 8 {
            a = Double((number >> 24) & 0xFF) / 255
            r = Double((number >> 16) & 0xFF) / 255
            g = Double((number >> 8) & 0xFF) / 255
            b = Double(number & 0xFF) / 255
        } else {
            a = 1
            r = Double((number >> 16) & 0xFF) / 255
            g = Double((number >> 8) & 0xFF) / 255
            b = Double(number & 0xFF) / 255
        }

        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }

    func hexString() -> String? {
        let uiColor = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard uiColor.getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }

        func component(_ value: CGFloat) -> Int {
            Int((min(max(value, 0), 1) * 255).rounded())
        }
        return String(format: "#%02X%02X%02X", component(r), component(g), component(b))
    }
}

enum ImagePalette {
    /// Average colour of the image plus a darker companion colour. Both are
    /// returned as hex strings so they can be stored in a theme.
    static func palette(from image: UIImage) -> (primary: String, secondary: String)? {
        guard let ciImage = CIImage(image: image) else { return nil }

        let extent = CIVector(cgRect: ciImage.extent)
        guard let filter = CIFilter(name: "CIAreaAverage", parameters: [
            kCIInputImageKey: ciImage,
            kCIInputExtentKey: extent
        ]), let output = filter.outputImage else {
            return nil
        }

        var bitmap = [UInt8](repeating: 0, count: 4)
        let context = CIContext(options: nil)
        context.render(
            output,
            toBitmap: &bitmap,
            rowBytes: 4,
            bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
            format: .RGBA8,
            colorSpace: CGColorSpaceCreateDeviceRGB()
        )

        let r = Double(bitmap[0]) / 255
        let g = Double(bitmap[1]) / 255
        let b = Double(bitmap[2]) / 255

        let primary = String(format: "#%02X%02X%02X", bitmap[0], bitmap[1], bitmap[2])
        let secondary = String(
            format: "#%02X%02X%02X",
            Int((r * 0.72 * 255).rounded()),
            Int((g * 0.72 * 255).rounded()),
            Int((b * 0.72 * 255).rounded())
        )
        return (primary, secondary)
    }
}

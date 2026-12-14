import Foundation

enum BeautyAssetKind: String, Codable, CaseIterable, Identifiable, Hashable {
    case wallpaper
    case icon
    case bubble
    case sticker

    var id: String { rawValue }

    var localizedTitle: LocalizedText {
        switch self {
        case .wallpaper: LocalizedText(zhHans: "壁纸", en: "Wallpaper")
        case .icon: LocalizedText(zhHans: "图标", en: "Icon")
        case .bubble: LocalizedText(zhHans: "气泡背景", en: "Bubble image")
        case .sticker: LocalizedText(zhHans: "贴纸", en: "Sticker")
        }
    }
}

/// A user imported image. The bytes live in the app's Assets directory and the
/// metadata lives in the JSON index, so deleting the index never leaves the
/// library pointing at a file the app cannot explain.
struct BeautyAsset: Identifiable, Codable, Hashable {
    let id: UUID
    var kind: BeautyAssetKind
    var fileName: String
    var originalName: String
    var importedAt: Date
    var pixelWidth: Int
    var pixelHeight: Int

    init(
        id: UUID = UUID(),
        kind: BeautyAssetKind,
        fileName: String,
        originalName: String,
        importedAt: Date = Date(),
        pixelWidth: Int,
        pixelHeight: Int
    ) {
        self.id = id
        self.kind = kind
        self.fileName = fileName
        self.originalName = originalName
        self.importedAt = importedAt
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
    }
}

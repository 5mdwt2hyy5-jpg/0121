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
enum BubbleStyle: String, Codable, CaseIterable, Identifiable, Hashable {
    case rounded
    case capsule
    case minimal

    var id: String { rawValue }

    var localizedTitle: LocalizedText {
        switch self {
        case .rounded: LocalizedText(zhHans: "圆角气泡", en: "Rounded")
        case .capsule: LocalizedText(zhHans: "胶囊气泡", en: "Capsule")
        case .minimal: LocalizedText(zhHans: "极简气泡", en: "Minimal")
        }
    }
}

enum ThemeButtonStyle: String, Codable, CaseIterable, Identifiable, Hashable {
    case rounded
    case capsule
    case minimal

    var id: String { rawValue }

    var localizedTitle: LocalizedText {
        switch self {
        case .rounded: LocalizedText(zhHans: "圆角按钮", en: "Rounded")
        case .capsule: LocalizedText(zhHans: "胶囊按钮", en: "Capsule")
        case .minimal: LocalizedText(zhHans: "文字按钮", en: "Minimal")
        }
    }
}

/// A theme for one third-party client. It only stores configuration values;
/// nothing here is executable code.
enum ThemeStyle: String, Codable, CaseIterable, Identifiable, Hashable {
    case iosNative
    case qqBubble
    case liquidGlass
    case cute
    case anime
    case minimal

    var id: String { rawValue }

    static var selectable: [ThemeStyle] { [.iosNative, .liquidGlass, .cute, .anime, .minimal] }

    var localizedTitle: LocalizedText {
        switch self {
        case .iosNative: LocalizedText(zhHans: "iOS 原生", en: "iOS native")
        case .qqBubble: LocalizedText(zhHans: "QQ 个性气泡", en: "QQ bubble")
        case .liquidGlass: LocalizedText(zhHans: "Liquid Glass", en: "Liquid Glass")
        case .cute: LocalizedText(zhHans: "可爱萌系", en: "Cute")
        case .anime: LocalizedText(zhHans: "动漫个性", en: "Anime")
        case .minimal: LocalizedText(zhHans: "极简高级", en: "Minimal")
        }
    }

    var symbolName: String {
        switch self {
        case .iosNative: "message"
        case .qqBubble: "bubble.left.and.bubble.right"
        case .liquidGlass: "sparkles"
        case .cute: "heart"
        case .anime: "star"
        case .minimal: "circle.dashed"
        }
    }
}

enum BubbleShape: String, Codable, CaseIterable, Identifiable, Hashable {
    case rounded
    case capsule
    case minimal
    case glass
    case cloud
    case heart
    case cat
    case bear
    case bunny
    case duck
    case bow
    case pixel
    case doodle
    case neon
    case film

    var id: String { rawValue }

    var localizedTitle: LocalizedText {
        switch self {
        case .rounded: LocalizedText(zhHans: "圆角气泡", en: "Rounded")
        case .capsule: LocalizedText(zhHans: "胶囊气泡", en: "Capsule")
        case .minimal: LocalizedText(zhHans: "极简气泡", en: "Minimal")
        case .glass: LocalizedText(zhHans: "透明玻璃", en: "Glass")
        case .cloud: LocalizedText(zhHans: "云朵气泡", en: "Cloud")
        case .heart: LocalizedText(zhHans: "爱心气泡", en: "Heart")
        case .cat: LocalizedText(zhHans: "猫咪气泡", en: "Cat")
        case .bear: LocalizedText(zhHans: "小熊气泡", en: "Bear")
        case .bunny: LocalizedText(zhHans: "兔耳气泡", en: "Bunny")
        case .duck: LocalizedText(zhHans: "小黄鸭气泡", en: "Duck")
        case .bow: LocalizedText(zhHans: "蝴蝶结气泡", en: "Bow")
        case .pixel: LocalizedText(zhHans: "像素气泡", en: "Pixel")
        case .doodle: LocalizedText(zhHans: "手绘涂鸦", en: "Doodle")
        case .neon: LocalizedText(zhHans: "赛博霓虹", en: "Neon")
        case .film: LocalizedText(zhHans: "复古胶片", en: "Film")
        }
    }
}

enum BubbleDecorationAnchor: String, Codable, CaseIterable, Identifiable, Hashable {
    case topLeading, top, topTrailing, leading, center, trailing, bottomLeading, bottom, bottomTrailing, free

    var id: String { rawValue }

    var localizedTitle: LocalizedText {
        switch self {
        case .topLeading: LocalizedText(zhHans: "左上", en: "Top left")
        case .top: LocalizedText(zhHans: "顶部", en: "Top")
        case .topTrailing: LocalizedText(zhHans: "右上", en: "Top right")
        case .leading: LocalizedText(zhHans: "左侧", en: "Left")
        case .center: LocalizedText(zhHans: "中心", en: "Center")
        case .trailing: LocalizedText(zhHans: "右侧", en: "Right")
        case .bottomLeading: LocalizedText(zhHans: "左下", en: "Bottom left")
        case .bottom: LocalizedText(zhHans: "底部", en: "Bottom")
        case .bottomTrailing: LocalizedText(zhHans: "右下", en: "Bottom right")
        case .free: LocalizedText(zhHans: "自由定位", en: "Free")
        }
    }
}

struct BubbleDecoration: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var symbol: String?
    var assetID: UUID?
    var anchor: BubbleDecorationAnchor = .topLeading
    var offsetX: Double = 0
    var offsetY: Double = 0
    var scale: Double = 1
    var rotation: Double = 0
    var opacity: Double = 1
    var mirrored: Bool = false
    var inside: Bool = false
    var layer: Int = 1
}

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
    var backgroundAssetID: UUID?
    var iconAssetID: UUID?
    var fontScale: Double
    var primaryHex: String?
    var secondaryHex: String?
    var navigationHex: String?
    var backgroundHex: String?
    var bubbleHex: String?
    var fontHex: String?
    var bubbleStyle: BubbleStyle?
    var buttonStyle: ThemeButtonStyle?
    var opacity: Double?
    var glassMaterial: Bool?
    var spacing: Double?
    var isFavorite: Bool
    var style: ThemeStyle?
    var leftBubbleHex: String?
    var rightBubbleHex: String?
    var leftBubbleStyle: BubbleStyle?
    var rightBubbleStyle: BubbleStyle?
    var leftBubbleImageID: UUID?
    var rightBubbleImageID: UUID?
    var bubbleImageInset: Double?
    var leftBubbleShape: BubbleShape?
    var rightBubbleShape: BubbleShape?
    var leftDecoration: String?
    var rightDecoration: String?
    var leftDecorationScale: Double?
    var rightDecorationScale: Double?
    var leftDecorationRotation: Double?
    var rightDecorationRotation: Double?
    var bubbleBorderWidth: Double?
    var bubbleBorderHex: String?
    var bubbleShadow: Bool?
    var bubbleAnimation: Bool?
    var bubbleGradient: Bool?
    var bubbleTextInset: Double?
    var tabBarHex: String?
    var tabBarIconHex: String?
    var tabBarSelectedHex: String?
    var douyinTopBarHex: String?
    var douyinTopBarTextHex: String?
    var douyinTopBarSelectedHex: String?
    var douyinBottomBarHex: String?
    var douyinBottomBarIconHex: String?
    var douyinBottomBarSelectedHex: String?
    var douyinBottomBarHeight: Double?
    var douyinBottomBarSpacing: Double?
    var douyinBottomBarWidth: Double?
    var douyinRightRailHex: String?
    var douyinRightRailIconHex: String?
    var douyinRightRailSize: Double?
    var douyinRightRailSpacing: Double?
    var tabBarHeight: Double?
    var tabBarSpacing: Double?
    var tabBarWidth: Double?
    var tabBarGlass: Bool?
    var leftDecorations: [BubbleDecoration]?
    var rightDecorations: [BubbleDecoration]?
    var leftBubbleFontHex: String?
    var rightBubbleFontHex: String?

    static let defaultCornerRadius: Double = 22
    static let cornerRadiusRange: ClosedRange<Double> = 8...28
    static let defaultFontScale: Double = 1.0
    static let fontScaleRange: ClosedRange<Double> = 0.85...1.25
    static let opacityRange: ClosedRange<Double> = 0.5...1.0
    static let spacingRange: ClosedRange<Double> = 4...24
    static let bubbleInsetRange: ClosedRange<Double> = 0...60
    static let bubbleBorderRange: ClosedRange<Double> = 0...6
    static let bubbleTextInsetRange: ClosedRange<Double> = 8...24
    static let decorationScaleRange: ClosedRange<Double> = 0.6...2.2

    init(
        id: UUID = UUID(),
        name: String,
        channel: SocialChannel,
        font: BeautyFontStyle = .system,
        accent: BeautyAccent = .sky,
        background: BeautyBackground = .pureWhite,
        cornerRadius: Double = BeautyScheme.defaultCornerRadius,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        backgroundAssetID: UUID? = nil,
        iconAssetID: UUID? = nil,
        fontScale: Double = BeautyScheme.defaultFontScale,
        primaryHex: String? = nil,
        secondaryHex: String? = nil,
        navigationHex: String? = nil,
        backgroundHex: String? = nil,
        bubbleHex: String? = nil,
        fontHex: String? = nil,
        bubbleStyle: BubbleStyle? = nil,
        buttonStyle: ThemeButtonStyle? = nil,
        opacity: Double? = nil,
        glassMaterial: Bool? = nil,
        spacing: Double? = nil,
        style: ThemeStyle? = nil,
        leftBubbleHex: String? = nil,
        rightBubbleHex: String? = nil,
        leftBubbleStyle: BubbleStyle? = nil,
        rightBubbleStyle: BubbleStyle? = nil,
        leftBubbleImageID: UUID? = nil,
        rightBubbleImageID: UUID? = nil,
        bubbleImageInset: Double? = nil,
        leftBubbleShape: BubbleShape? = nil,
        rightBubbleShape: BubbleShape? = nil,
        leftDecoration: String? = nil,
        rightDecoration: String? = nil,
        leftDecorationScale: Double? = nil,
        rightDecorationScale: Double? = nil,
        leftDecorationRotation: Double? = nil,
        rightDecorationRotation: Double? = nil,
        bubbleBorderWidth: Double? = nil,
        bubbleBorderHex: String? = nil,
        bubbleShadow: Bool? = nil,
        bubbleAnimation: Bool? = nil,
        bubbleGradient: Bool? = nil,
        bubbleTextInset: Double? = nil,
        tabBarHex: String? = nil,
        tabBarIconHex: String? = nil,
        tabBarSelectedHex: String? = nil,
        douyinTopBarHex: String? = nil,
        douyinTopBarTextHex: String? = nil,
        douyinTopBarSelectedHex: String? = nil,
        douyinBottomBarHex: String? = nil,
        douyinBottomBarIconHex: String? = nil,
        douyinBottomBarSelectedHex: String? = nil,
        douyinBottomBarHeight: Double? = nil,
        douyinBottomBarSpacing: Double? = nil,
        douyinBottomBarWidth: Double? = nil,
        douyinRightRailHex: String? = nil,
        douyinRightRailIconHex: String? = nil,
        douyinRightRailSize: Double? = nil,
        douyinRightRailSpacing: Double? = nil,
        tabBarHeight: Double? = nil,
        tabBarSpacing: Double? = nil,
        tabBarWidth: Double? = nil,
        tabBarGlass: Bool? = nil,
        leftDecorations: [BubbleDecoration]? = nil,
        rightDecorations: [BubbleDecoration]? = nil,
        leftBubbleFontHex: String? = nil,
        rightBubbleFontHex: String? = nil,
        isFavorite: Bool = false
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
        self.backgroundAssetID = backgroundAssetID
        self.iconAssetID = iconAssetID
        self.fontScale = fontScale
        self.primaryHex = primaryHex
        self.secondaryHex = secondaryHex
        self.navigationHex = navigationHex
        self.backgroundHex = backgroundHex
        self.bubbleHex = bubbleHex
        self.fontHex = fontHex
        self.bubbleStyle = bubbleStyle
        self.buttonStyle = buttonStyle
        self.opacity = opacity
        self.glassMaterial = glassMaterial
        self.spacing = spacing
        self.style = style
        self.leftBubbleHex = leftBubbleHex
        self.rightBubbleHex = rightBubbleHex
        self.leftBubbleStyle = leftBubbleStyle
        self.rightBubbleStyle = rightBubbleStyle
        self.leftBubbleImageID = leftBubbleImageID
        self.rightBubbleImageID = rightBubbleImageID
        self.bubbleImageInset = bubbleImageInset
        self.leftBubbleShape = leftBubbleShape
        self.rightBubbleShape = rightBubbleShape
        self.leftDecoration = leftDecoration
        self.rightDecoration = rightDecoration
        self.leftDecorationScale = leftDecorationScale
        self.rightDecorationScale = rightDecorationScale
        self.leftDecorationRotation = leftDecorationRotation
        self.rightDecorationRotation = rightDecorationRotation
        self.bubbleBorderWidth = bubbleBorderWidth
        self.bubbleBorderHex = bubbleBorderHex
        self.bubbleShadow = bubbleShadow
        self.bubbleAnimation = bubbleAnimation
        self.bubbleGradient = bubbleGradient
        self.bubbleTextInset = bubbleTextInset
        self.tabBarHex = tabBarHex
        self.tabBarIconHex = tabBarIconHex
        self.tabBarSelectedHex = tabBarSelectedHex
        self.douyinTopBarHex = douyinTopBarHex
        self.douyinTopBarTextHex = douyinTopBarTextHex
        self.douyinTopBarSelectedHex = douyinTopBarSelectedHex
        self.douyinBottomBarHex = douyinBottomBarHex
        self.douyinBottomBarIconHex = douyinBottomBarIconHex
        self.douyinBottomBarSelectedHex = douyinBottomBarSelectedHex
        self.douyinBottomBarHeight = douyinBottomBarHeight
        self.douyinBottomBarSpacing = douyinBottomBarSpacing
        self.douyinBottomBarWidth = douyinBottomBarWidth
        self.douyinRightRailHex = douyinRightRailHex
        self.douyinRightRailIconHex = douyinRightRailIconHex
        self.douyinRightRailSize = douyinRightRailSize
        self.douyinRightRailSpacing = douyinRightRailSpacing
        self.tabBarHeight = tabBarHeight
        self.tabBarSpacing = tabBarSpacing
        self.tabBarWidth = tabBarWidth
        self.tabBarGlass = tabBarGlass
        self.leftDecorations = leftDecorations
        self.rightDecorations = rightDecorations
        self.leftBubbleFontHex = leftBubbleFontHex
        self.rightBubbleFontHex = rightBubbleFontHex
        self.isFavorite = isFavorite
    }

    /// Hand written decoding keeps presets written by earlier builds readable:
    /// the asset identifiers and the text scale were added later and default to
    /// "no wallpaper / no icon / 100%".
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        channel = try container.decode(SocialChannel.self, forKey: .channel)
        font = try container.decodeIfPresent(BeautyFontStyle.self, forKey: .font) ?? .system
        accent = try container.decodeIfPresent(BeautyAccent.self, forKey: .accent) ?? .sky
        background = try container.decodeIfPresent(BeautyBackground.self, forKey: .background) ?? .pureWhite
        cornerRadius = try container.decodeIfPresent(Double.self, forKey: .cornerRadius) ?? BeautyScheme.defaultCornerRadius
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
        backgroundAssetID = try container.decodeIfPresent(UUID.self, forKey: .backgroundAssetID)
        iconAssetID = try container.decodeIfPresent(UUID.self, forKey: .iconAssetID)
        fontScale = try container.decodeIfPresent(Double.self, forKey: .fontScale) ?? BeautyScheme.defaultFontScale
        primaryHex = try container.decodeIfPresent(String.self, forKey: .primaryHex)
        secondaryHex = try container.decodeIfPresent(String.self, forKey: .secondaryHex)
        navigationHex = try container.decodeIfPresent(String.self, forKey: .navigationHex)
        backgroundHex = try container.decodeIfPresent(String.self, forKey: .backgroundHex)
        bubbleHex = try container.decodeIfPresent(String.self, forKey: .bubbleHex)
        fontHex = try container.decodeIfPresent(String.self, forKey: .fontHex)
        bubbleStyle = try container.decodeIfPresent(BubbleStyle.self, forKey: .bubbleStyle)
        buttonStyle = try container.decodeIfPresent(ThemeButtonStyle.self, forKey: .buttonStyle)
        opacity = try container.decodeIfPresent(Double.self, forKey: .opacity)
        glassMaterial = try container.decodeIfPresent(Bool.self, forKey: .glassMaterial)
        spacing = try container.decodeIfPresent(Double.self, forKey: .spacing)
        isFavorite = try container.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
        style = try container.decodeIfPresent(ThemeStyle.self, forKey: .style)
        leftBubbleHex = try container.decodeIfPresent(String.self, forKey: .leftBubbleHex)
        rightBubbleHex = try container.decodeIfPresent(String.self, forKey: .rightBubbleHex)
        leftBubbleStyle = try container.decodeIfPresent(BubbleStyle.self, forKey: .leftBubbleStyle)
        rightBubbleStyle = try container.decodeIfPresent(BubbleStyle.self, forKey: .rightBubbleStyle)
        leftBubbleImageID = try container.decodeIfPresent(UUID.self, forKey: .leftBubbleImageID)
        rightBubbleImageID = try container.decodeIfPresent(UUID.self, forKey: .rightBubbleImageID)
        bubbleImageInset = try container.decodeIfPresent(Double.self, forKey: .bubbleImageInset)
        leftBubbleShape = try container.decodeIfPresent(BubbleShape.self, forKey: .leftBubbleShape)
        rightBubbleShape = try container.decodeIfPresent(BubbleShape.self, forKey: .rightBubbleShape)
        leftDecoration = try container.decodeIfPresent(String.self, forKey: .leftDecoration)
        rightDecoration = try container.decodeIfPresent(String.self, forKey: .rightDecoration)
        leftDecorationScale = try container.decodeIfPresent(Double.self, forKey: .leftDecorationScale)
        rightDecorationScale = try container.decodeIfPresent(Double.self, forKey: .rightDecorationScale)
        leftDecorationRotation = try container.decodeIfPresent(Double.self, forKey: .leftDecorationRotation)
        rightDecorationRotation = try container.decodeIfPresent(Double.self, forKey: .rightDecorationRotation)
        bubbleBorderWidth = try container.decodeIfPresent(Double.self, forKey: .bubbleBorderWidth)
        bubbleBorderHex = try container.decodeIfPresent(String.self, forKey: .bubbleBorderHex)
        bubbleShadow = try container.decodeIfPresent(Bool.self, forKey: .bubbleShadow)
        bubbleAnimation = try container.decodeIfPresent(Bool.self, forKey: .bubbleAnimation)
        bubbleGradient = try container.decodeIfPresent(Bool.self, forKey: .bubbleGradient)
        bubbleTextInset = try container.decodeIfPresent(Double.self, forKey: .bubbleTextInset)
        tabBarHex = try container.decodeIfPresent(String.self, forKey: .tabBarHex)
        tabBarIconHex = try container.decodeIfPresent(String.self, forKey: .tabBarIconHex)
        tabBarSelectedHex = try container.decodeIfPresent(String.self, forKey: .tabBarSelectedHex)
        douyinTopBarHex = try container.decodeIfPresent(String.self, forKey: .douyinTopBarHex)
        douyinTopBarTextHex = try container.decodeIfPresent(String.self, forKey: .douyinTopBarTextHex)
        douyinTopBarSelectedHex = try container.decodeIfPresent(String.self, forKey: .douyinTopBarSelectedHex)
        douyinBottomBarHex = try container.decodeIfPresent(String.self, forKey: .douyinBottomBarHex)
        douyinBottomBarIconHex = try container.decodeIfPresent(String.self, forKey: .douyinBottomBarIconHex)
        douyinBottomBarSelectedHex = try container.decodeIfPresent(String.self, forKey: .douyinBottomBarSelectedHex)
        douyinBottomBarHeight = try container.decodeIfPresent(Double.self, forKey: .douyinBottomBarHeight)
        douyinBottomBarSpacing = try container.decodeIfPresent(Double.self, forKey: .douyinBottomBarSpacing)
        douyinBottomBarWidth = try container.decodeIfPresent(Double.self, forKey: .douyinBottomBarWidth)
        douyinRightRailHex = try container.decodeIfPresent(String.self, forKey: .douyinRightRailHex)
        douyinRightRailIconHex = try container.decodeIfPresent(String.self, forKey: .douyinRightRailIconHex)
        douyinRightRailSize = try container.decodeIfPresent(Double.self, forKey: .douyinRightRailSize)
        douyinRightRailSpacing = try container.decodeIfPresent(Double.self, forKey: .douyinRightRailSpacing)
        tabBarHeight = try container.decodeIfPresent(Double.self, forKey: .tabBarHeight)
        tabBarSpacing = try container.decodeIfPresent(Double.self, forKey: .tabBarSpacing)
        tabBarWidth = try container.decodeIfPresent(Double.self, forKey: .tabBarWidth)
        tabBarGlass = try container.decodeIfPresent(Bool.self, forKey: .tabBarGlass)
        leftDecorations = try container.decodeIfPresent([BubbleDecoration].self, forKey: .leftDecorations)
        rightDecorations = try container.decodeIfPresent([BubbleDecoration].self, forKey: .rightDecorations)
        leftBubbleFontHex = try container.decodeIfPresent(String.self, forKey: .leftBubbleFontHex)
        rightBubbleFontHex = try container.decodeIfPresent(String.self, forKey: .rightBubbleFontHex)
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
        fontScale = BeautyScheme.defaultFontScale
        backgroundAssetID = nil
        iconAssetID = nil
        primaryHex = nil
        secondaryHex = nil
        navigationHex = nil
        backgroundHex = nil
        bubbleHex = nil
        fontHex = nil
        bubbleStyle = nil
        buttonStyle = nil
        opacity = nil
        glassMaterial = nil
        spacing = nil
        style = nil
        leftBubbleHex = nil
        rightBubbleHex = nil
        leftBubbleStyle = nil
        rightBubbleStyle = nil
        leftBubbleImageID = nil
        rightBubbleImageID = nil
        bubbleImageInset = nil
        leftBubbleShape = nil
        rightBubbleShape = nil
        leftDecoration = nil
        rightDecoration = nil
        leftDecorationScale = nil
        rightDecorationScale = nil
        leftDecorationRotation = nil
        rightDecorationRotation = nil
        bubbleBorderWidth = nil
        bubbleBorderHex = nil
        bubbleShadow = nil
        bubbleAnimation = nil
        bubbleGradient = nil
        bubbleTextInset = nil
        tabBarHex = nil
        tabBarIconHex = nil
        tabBarSelectedHex = nil
        douyinTopBarHex = nil
        douyinTopBarTextHex = nil
        douyinTopBarSelectedHex = nil
        douyinBottomBarHex = nil
        douyinBottomBarIconHex = nil
        douyinBottomBarSelectedHex = nil
        douyinBottomBarHeight = nil
        douyinBottomBarSpacing = nil
        douyinBottomBarWidth = nil
        douyinRightRailHex = nil
        douyinRightRailIconHex = nil
        douyinRightRailSize = nil
        douyinRightRailSpacing = nil
        tabBarHeight = nil
        tabBarSpacing = nil
        tabBarWidth = nil
        tabBarGlass = nil
        leftDecorations = nil
        rightDecorations = nil
        leftBubbleFontHex = nil
        rightBubbleFontHex = nil
        updatedAt = Date()
    }
}

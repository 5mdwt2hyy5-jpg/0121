import Foundation

/// Client UI areas that can be described and previewed. Applying them for real
/// is not implemented; each area explains its actual dependency.
enum ClientAdaptationArea: String, CaseIterable, Identifiable {
    case chat
    case tabBar
    case search
    case profile
    case launch

    var id: String { rawValue }

    var title: LocalizedText {
        switch self {
        case .chat: LocalizedText(zhHans: "聊天界面", en: "Chat screen")
        case .tabBar: LocalizedText(zhHans: "底部导航栏", en: "Tab bar")
        case .search: LocalizedText(zhHans: "搜索界面", en: "Search screen")
        case .profile: LocalizedText(zhHans: "个人资料页", en: "Profile screen")
        case .launch: LocalizedText(zhHans: "启动界面", en: "Launch screen")
        }
    }

    var detail: LocalizedText {
        switch self {
        case .chat:
            LocalizedText(
                zhHans: "聊天界面的气泡颜色、字体、圆角与背景属于客户端界面资源。要真正改变它，需要在目标客户端进程内加载受支持的兼容插件，或使用你自己的客户端修改方案；本应用目前只能预览外观。",
                en: "Bubble colours, fonts, corner radii and the background belong to the client's own UI resources. Changing them for real requires a supported compatibility plugin loaded inside the target client, or your own client modification. This app can only preview the look today."
            )
        case .tabBar:
            LocalizedText(
                zhHans: "客户端底栏由目标客户端自己绘制，第三方应用无法替换。本应用的预览只展示配色方案，不会影响目标客户端的底栏。",
                en: "The client tab bar is drawn by the target client itself and cannot be replaced by another app. This app's preview only shows the palette; it never affects the target client's bar."
            )
        case .search:
            LocalizedText(
                zhHans: "搜索页的圆角与背景同样属于客户端资源，需要插件适配；本应用不做任何注入。",
                en: "The search screen's corners and background are also client resources that need plugin adaptation. This app performs no injection."
            )
        case .profile:
            LocalizedText(
                zhHans: "个人资料页包含头像、背景图与文字样式。本应用可以生成配套素材，但应用素材仍然依赖客户端修改能力。",
                en: "The profile screen combines avatar, background image and typography. This app can produce matching assets, but applying them still depends on client modification."
            )
        case .launch:
            LocalizedText(
                zhHans: "启动图由客户端包内的资源决定。替换启动图属于修改客户端文件，会破坏签名，属于高风险操作。",
                en: "The launch image comes from resources inside the client bundle. Replacing it modifies client files, breaks signing and is a high risk operation."
            )
        }
    }

    var relatedRiskID: String {
        switch self {
        case .chat, .tabBar, .search, .profile, .launch: "client-binary"
        }
    }
}

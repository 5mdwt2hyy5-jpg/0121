import SwiftUI
import UIKit

enum IPAComponentKind: String, CaseIterable {
    case navigation
    case bubble
    case bottomBar
    case topBar
    case rightRail
    case font

    func title(_ language: AppLanguage) -> String {
        switch self {
        case .navigation: LocalizedText(zhHans: "导航栏", en: "Navigation").value(for: language)
        case .bubble: LocalizedText(zhHans: "气泡", en: "Bubbles").value(for: language)
        case .bottomBar: LocalizedText(zhHans: "底栏", en: "Bottom bar").value(for: language)
        case .topBar: LocalizedText(zhHans: "顶栏", en: "Top bar").value(for: language)
        case .rightRail: LocalizedText(zhHans: "右侧按钮", en: "Right-side buttons").value(for: language)
        case .font: LocalizedText(zhHans: "字体", en: "Fonts").value(for: language)
        }
    }
}

struct IPAComponentResourceSet {
    var images: [(path: String, image: UIImage)] = []
    var fonts: [String] = []
    var hasAssetsCar = false
    var imported = false
}

/// Reads loose component resources from the user's imported IPA. If the target
/// keeps them in Assets.car or code, nothing is fabricated and the UI says so.
struct IPAComponentResourcesSection: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    let kind: IPAComponentKind
    let channel: SocialChannel
    @State private var resources = IPAComponentResourceSet()

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var bundleID: String {
        switch channel {
        case .qq: return "com.tencent.mqq"
        case .douyin: return "com.ss.iphone.ugc.Aweme"
        default: return "com.tencent.xin"
        }
    }

    var body: some View {
        Section {
            if !resources.imported {
                Text(t("还没有导入这个 App 的 IPA；导入后会把可识别的散装资源列在这里。", "No IPA for this app has been imported; recognizable loose resources will be listed here after import."))
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } else if resources.images.isEmpty && resources.fonts.isEmpty {
                Text(resources.hasAssetsCar
                     ? t("IPA 含 Assets.car；该类资源可能在编译资源中，当前无法提取到预览页。", "The IPA contains Assets.car; this resource may be compiled and cannot be extracted into this preview.")
                     : t("没有找到可识别的散装 \(kind.title(language)) 资源。", "No recognizable loose \(kind.title(language)) resources were found."))
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } else {
                if !resources.fonts.isEmpty {
                    ForEach(resources.fonts, id: \.self) { font in
                        Label(font, systemImage: "textformat")
                            .font(.caption)
                    }
                    Text(t("字体文件已发现；当前预览仍使用系统字体，不能自动加载客户端字体。", "Font files found; the preview still uses system fonts and cannot load client fonts automatically."))
                        .font(.caption2)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
                if !resources.images.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(resources.images.prefix(4), id: \.path) { item in
                                VStack(alignment: .leading, spacing: 3) {
                                    Image(uiImage: item.image)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(maxWidth: 96, maxHeight: 56)
                                    Text((item.path as NSString).lastPathComponent)
                                        .font(.system(size: 8).monospaced())
                                        .foregroundStyle(GlassTheme.Palette.textTertiary)
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                }
                Text(t("以上来自你导入 IPA 内的散装文件，是否为目标版本实际加载路径仍需验证。", "These come from loose files in your imported IPA; whether they are the target version's actual loaded paths still needs verification."))
                    .font(.caption2)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }
        } header: {
            Text(t("IPA 真实资源 · \(kind.title(language))", "IPA resources · \(kind.title(language))"))
        } footer: {
            Text(t("只读取你导入的 IPA；不会上传，也不会把候选文件标成已验证的气泡/底栏。", "Only your imported IPA is read; nothing is uploaded and candidates are not marked as verified bubbles/tab bar."))
        }
        .task(id: container.analysisStore.analyses.count) {
            load()
        }
    }

    private func load() {
        resources = IPAComponentResourceSet()
        guard let analysis = container.analysisStore.analyses.first(where: { $0.bundleIdentifier == bundleID }),
              let url = container.ipaAnalysisService.storedFileURL(for: analysis),
              let data = try? Data(contentsOf: url, options: .mappedIfSafe),
              let archive = try? ZipArchive(data: data) else { return }
        resources.imported = true
        resources.hasAssetsCar = analysis.hasAssetsCar == true
        let keywords: [String]
        switch kind {
        case .navigation: keywords = ["navbar", "navigation", "titlebar", "nav_bar"]
        case .bubble: keywords = ["bubble", "chatroom", "chat_bubble"]
        case .bottomBar: keywords = ["tabbar", "tab_bar", "bottomtab", "bottom_bar", "tab-"]
        case .topBar: keywords = ["topbar", "top_bar", "titlebar", "headerbar"]
        case .rightRail: keywords = ["rightrail", "right_rail", "rightbar", "actionbar"]
        case .font: keywords = []
        }
        for entry in archive.entries {
            let fileName = (entry.path as NSString).lastPathComponent
            let name = fileName.lowercased()
            let ext = (name as NSString).pathExtension
            if kind == .font {
                if ["ttf", "otf", "ttc"].contains(ext) {
                    resources.fonts.append(fileName)
                }
                continue
            }
            guard ["png", "jpg", "jpeg"].contains(ext),
                  keywords.contains(where: { name.contains($0) || entry.path.lowercased().contains($0) }),
                  entry.uncompressedSize <= 8 * 1024 * 1024,
                  let imageData = try? archive.data(for: entry, limit: 8 * 1024 * 1024),
                  let image = UIImage(data: imageData) else { continue }
            resources.images.append((entry.path, image))
        }
    }
}

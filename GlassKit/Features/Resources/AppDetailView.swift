import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
import UIKit

/// App workspace for QQ/WeChat in the reoriented IPA-editing product.
struct AppDetailView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    let channel: SocialChannel

    @State private var editorScheme: BeautyScheme?
    @State private var showImporter = false
    @State private var importMessage: String?
    @State private var importError: String?
    @State private var exportURL: URL?
    @State private var exportError: String?
    @State private var photoItem: PhotosPickerItem?
    @State private var imageDraft: ImageThemeDraft?

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var appTitle: String {
        switch channel {
        case .wechat: t("微信", "WeChat")
        case .douyin: "抖音"
        default: "QQ"
        }
    }

    private var subtitle: String {
        switch channel {
        case .qq: t("个性化聊天体验与界面美化", "Personal chat experience and UI theming")
        case .douyin: t("顶栏、底栏、右侧按钮与气泡独立模块", "Separate top bar, bottom bar, right-side buttons and bubble modules")
        default: t("让日常交流拥有更多个性", "More personality in everyday chats")
        }
    }

    private var bundleID: String {
        switch channel {
        case .qq: "com.tencent.mqq"
        case .douyin: "com.ss.iphone.ugc.Aweme"
        default: "com.tencent.xin"
        }
    }

    private var latestAnalysis: IPAAnalysis? {
        container.analysisStore.analyses.first { $0.bundleIdentifier == bundleID }
    }

    private var schemes: [BeautyScheme] {
        container.beautyModel.schemes(for: channel)
    }

    var body: some View {
        List {
            appHeaderSection

            Section {
                Button {
                    var scheme = BeautyScheme(name: t("新的主题", "New theme"), channel: channel)
                    scheme.style = .iosNative
                    editorScheme = scheme
                } label: {
                    Label(t("DIY 个性化编辑", "DIY editing"), systemImage: "pencil")
                }
                if channel == .douyin {
                    NavigationLink {
                        BubbleStudioView(initialChannel: .douyin)
                    } label: {
                        Label(t("气泡", "Bubbles"), systemImage: "bubble.left.and.bubble.right")
                    }
                    NavigationLink {
                        DouyinTopBarCustomizationView()
                    } label: {
                        Label(t("顶栏", "Top bar"), systemImage: "rectangle.topthird.inset.filled")
                    }
                    NavigationLink {
                        DouyinBottomBarCustomizationView()
                    } label: {
                        Label(t("底栏", "Bottom bar"), systemImage: "rectangle.bottomthird.inset.filled")
                    }
                    NavigationLink {
                        DouyinRightRailCustomizationView()
                    } label: {
                        Label(t("右侧按钮", "Right-side buttons"), systemImage: "slider.vertical.3")
                    }
                } else {
                    NavigationLink {
                        BubbleStudioView(initialChannel: channel)
                    } label: {
                        Label(t("聊天气泡", "Chat bubbles"), systemImage: "bubble.left.and.bubble.right")
                    }
                    NavigationLink {
                        NavigationCustomizationView(channel: channel)
                    } label: {
                        Label(t("导航栏", "Navigation bar"), systemImage: "rectangle.topthird.inset.filled")
                    }
                    NavigationLink {
                        FontCustomizationView(channel: channel)
                    } label: {
                        Label(t("字体", "Typography"), systemImage: "textformat")
                    }
                    NavigationLink {
                        BottomBarCustomizationView(channel: channel)
                    } label: {
                        Label(t("底栏", "Bottom bar"), systemImage: "rectangle.bottomthird.inset.filled")
                    }
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label(t("上传图片生成", "Generate from image"), systemImage: "photo.badge.plus")
                    }
                }
            } header: {
                Text(t("核心美化功能", "Core theming"))
            } footer: {
                Text(channel == .douyin
                     ? t("抖音使用自己的气泡、顶栏、底栏、右侧按钮模块；每个页面只编辑和预览对应组件，不显示 QQ/微信。", "Douyin uses its own bubble, top bar, bottom bar and right-side button modules; each page edits/previews only its component and never shows QQ/WeChat.")
                     : t("气泡、导航栏、字体、底栏各自进入独立编辑与预览页；气泡页不再显示 QQ/微信切换。", "Bubbles, navigation bar, typography and bottom bar each have a separate editor/preview page; the bubble page no longer shows a QQ/WeChat picker."))
            }

            Section {
                Button { showImporter = true } label: {
                    Label(t("导入主题", "Import theme"), systemImage: "square.and.arrow.down")
                }
                Button { exportLatestTheme() } label: {
                    Label(t("导出主题", "Export theme"), systemImage: "square.and.arrow.up")
                }
                if let exportURL {
                    ShareLink(item: exportURL) {
                        Label(t("分享导出的主题包", "Share exported theme"), systemImage: "link")
                    }
                }
                if let importMessage {
                    Text(importMessage).font(.caption).foregroundStyle(GlassTheme.Palette.success)
                }
                if let importError {
                    Text(importError).font(.caption).foregroundStyle(GlassTheme.Palette.danger)
                }
                if let exportError {
                    Text(exportError).font(.caption).foregroundStyle(GlassTheme.Palette.danger)
                }
            } header: {
                Text(t("导入 / 导出主题", "Import / export theme"))
            } footer: {
                Text(t("主题包只包含主题配置和素材，不包含 IPA，不执行签名。", "A theme package contains theme data and assets only, not an IPA, and does not sign anything."))
            }

            Section {
                if let analysis = latestAnalysis {
                    Text(t("已检测到 \(analysis.fileName)；主题保存后可继续修改 IPA 中的散装资源。", "Detected \(analysis.fileName); after saving a theme you can modify loose resources in this IPA."))
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                    NavigationLink {
                        IPAProcessView(analysis: analysis)
                    } label: {
                        Label(t("用已保存主题修改 IPA", "Modify IPA with a saved theme"), systemImage: "doc.zipper")
                    }
                } else {
                    Text(t("还没有导入这个 App 的 IPA。需要修改真实资源时，请到文件页导入已解密 IPA。", "No IPA for this app has been imported. To modify real resources, import a decrypted IPA in Files."))
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                    Button {
                        container.router.open(.files)
                    } label: {
                        Label(t("去文件页导入 IPA", "Import IPA in Files"), systemImage: "square.and.arrow.down")
                    }
                }
            } header: {
                Text(t("应用到 IPA", "Apply to IPA"))
            } footer: {
                Text(t("只有导入了 IPA 才会显示修改入口；未导入时只提示，不阻止编辑和保存主题。", "The modify entry appears only when an IPA is imported; otherwise it only prompts and never blocks editing or saving themes."))
            }

            Section {
                IPAEffectPreviewView(channel: channel)
                    .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))
            } header: {
                Text(t("IPA 实际资源预览", "Actual IPA resource preview"))
            } footer: {
                Text(t("导入 IPA 并完成资源替换后，这里显示修改后 IPA 内写入的实际资源图片；它仍然不是目标 App 的聊天界面截图，真机效果需要另行验证。",
                       "After importing an IPA and replacing resources, this shows the actual resource images written into the modified IPA; it is still not a screenshot of the target app's chat UI, which needs separate device verification."))
            }

            Section {
                NavigationLink {
                    ThemeRecordsView(channel: channel)
                } label: {
                    Label(t("主题制作记录", "Theme records"), systemImage: "paintpalette")
                }
            }

            Section {
                NavigationLink {
                    ActivityLogView()
                } label: {
                    Label(t("操作记录", "Activity log"), systemImage: "list.bullet")
                }
            }

            Section {
                Text(t("导出的是未签名 IPA；签名由你在爱思等外部工具中自行完成，本应用不执行签名，也不要求证书。",
                       "The exported file is an unsigned IPA; sign it yourself in 爱思 or another external tool. This app does not sign and does not require certificates."))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                    .listRowBackground(Color.clear)
            }

        }
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(appTitle)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editorScheme) { scheme in
            NavigationStack {
                BeautySchemeEditorView(scheme: scheme, isNew: true)
            }
            .environment(container)
            .environment(container.settings)
        }
        .sheet(item: $imageDraft) { draft in
            NavigationStack {
                ImageThemeSheet(draft: draft, channel: channel)
            }
            .environment(container)
            .environment(container.settings)
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [UTType(filenameExtension: "glasstheme") ?? .data], allowsMultipleSelection: false) { result in
            handleImport(result)
        }
        .onChange(of: photoItem?.itemIdentifier) { _, _ in
            guard let item = photoItem else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    let variants = ThemeImageGenerator.variants(from: image)
                    if !variants.isEmpty {
                        imageDraft = ImageThemeDraft(name: t("图片主题", "Image theme"), variants: variants)
                    }
                }
            }
        }
    }

    private var appHeaderSection: some View {
        Section {
            VStack(spacing: 8) {
                AppIconView(channel: channel, size: 88)
                    .shadow(color: Color.black.opacity(0.12), radius: 10, y: 4)
                Text(appTitle)
                    .font(.title2.weight(.semibold))
                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                    .multilineTextAlignment(.center)
                Text(latestAnalysis == nil
                     ? t("未导入 IPA", "No IPA imported")
                     : (latestAnalysis?.version.map { "v\($0)" } ?? t("已导入 IPA", "IPA imported")))
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                Text(analysisStatus)
                    .font(.caption2)
                    .foregroundStyle(GlassTheme.Palette.textTertiary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .listRowBackground(Color.clear)
        }
    }

    private var analysisStatus: String {
        guard let analysis = latestAnalysis else {
            return t("导入 IPA 后显示资源分析状态", "Import an IPA to see resource analysis status")
        }
        return t("IPA 分析：", "IPA analysis: ") + analysis.status.localizedTitle.value(for: language)
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        importMessage = nil
        importError = nil
        switch result {
        case .failure(let error):
            importError = error.localizedDescription
        case .success(let urls):
            guard let url = urls.first else { return }
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            do {
                let data = try Data(contentsOf: url)
                var scheme = try ThemePackageService().readPackage(data: data, assetLibrary: container.assetLibrary)
                scheme.channel = channel
                let outcome = container.beautyModel.save(scheme)
                switch outcome {
                case .created, .updated: importMessage = t("主题包已导入并保存。", "Theme package imported and saved.")
                default: importError = t("主题包已读取，但保存失败。", "Theme package was read but could not be saved.")
                }
            } catch {
                importError = error.localizedDescription
            }
        }
    }

    private func exportLatestTheme() {
        exportURL = nil
        exportError = nil
        guard let scheme = schemes.first else {
            exportError = t("还没有可导出的主题。", "No theme to export yet.")
            return
        }
        do {
            let appVersion = container.bundle.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
            let exported = try ThemePackageService().export(scheme: scheme, assetLibrary: container.assetLibrary, appVersion: appVersion)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(exported.fileName)
            try exported.data.write(to: url, options: .atomic)
            exportURL = url
        } catch {
            exportError = error.localizedDescription
        }
    }
}

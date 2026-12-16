import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
import UIKit

/// App workspace for QQ or WeChat. Uses the system appearance and a native list
/// hierarchy: app info and core functions first, themes, preview, DIY, then
/// connection/signing at the bottom.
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
    @State private var extractedIcon: UIImage?

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var appTitle: String {
        channel == .wechat ? t("微信", "WeChat") : "QQ"
    }

    private var subtitle: String {
        channel == .qq
            ? t("个性化聊天体验与界面美化", "Personal chat experience and UI theming")
            : t("让日常交流拥有更多个性", "More personality in everyday chats")
    }

    private var bundleID: String {
        channel == .qq ? "com.tencent.mqq" : "com.tencent.xin"
    }

    private var latestAnalysis: IPAAnalysis? {
        container.analysisStore.analyses.first { $0.bundleIdentifier == bundleID }
    }

    private var schemes: [BeautyScheme] {
        container.beautyModel.schemes(for: channel)
    }

    private var previewScheme: BeautyScheme {
        schemes.first ?? ThemePresetCatalog.all[0].scheme(channel: channel, language: language)
    }

    private var signingSummary: SigningEnvironmentSummary {
        container.signingInspector.inspect()
    }

    var body: some View {
        List {
            Section {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .listRowBackground(Color.clear)
            }

            appInfoSection
            coreFunctionsSection

            Section {
                ForEach(ThemePresetCatalog.all) { preset in
                    NavigationLink {
                        ThemeDetailView(preset: preset, initialChannel: channel)
                    } label: {
                        HStack(spacing: 10) {
                            Circle()
                                .fill(Color(hex: preset.primaryHex) ?? .accentColor)
                                .frame(width: 18, height: 18)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(preset.name.value(for: language))
                                    .font(.subheadline)
                                Text(preset.detail.value(for: language))
                                    .font(.caption)
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Label(t("上传图片生成主题", "Generate theme from an image"), systemImage: "photo.badge.plus")
                }
                NavigationLink {
                    BubbleStudioView(initialChannel: channel)
                } label: {
                    Label(t("图片 / 系统 AI 气泡生成", "Image / system AI bubble generation"), systemImage: "sparkles")
                }
            } header: {
                Text(t("主题资源", "Theme resources"))
            } footer: {
                Text(t("图片生成使用本机颜色分析；系统 AI 需要设备支持 Apple Intelligence。生成后可在编辑器中继续调整。",
                       "Image generation uses local colour analysis; system AI requires an Apple Intelligence device. The result stays editable."))
            }

            Section {
                if schemes.isEmpty {
                    Text(t("还没有这个 App 的主题。", "No themes for this app yet."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                } else {
                    ForEach(schemes) { scheme in
                        NavigationLink {
                            UserThemeDetailView(scheme: scheme)
                        } label: {
                            Text(scheme.trimmedName)
                        }
                    }
                }
                Button { showImporter = true } label: {
                    Label(t("导入主题包", "Import theme package"), systemImage: "square.and.arrow.down")
                }
                Button { exportLatestTheme() } label: {
                    Label(t("导出最近主题包", "Export latest theme package"), systemImage: "square.and.arrow.up")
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
                Text(t("我的主题", "My themes"))
            } footer: {
                Text(t("导入会保留原主题配置、图片和装饰素材；主题包不包含 IPA。", "Import keeps the theme configuration, images and decorations; a theme package is not an IPA."))
            }

            Section {
                ThemeDemoView(scheme: previewScheme)
                    .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))
            } header: {
                Text(t("效果预览", "Effect preview"))
            } footer: {
                Text(t("这是本应用内的设计预览，不代表目标 App 已应用；资源替换预览和真机生效要分别验证。",
                       "This is an in-app design preview, not a claim that the target app applied it; resource replacement and real-device verification are separate stages."))
            }

            Section {
                Button {
                    var scheme = BeautyScheme(name: t("新的主题", "New theme"), channel: channel)
                    scheme.style = channel == .qq ? .qqBubble : .iosNative
                    editorScheme = scheme
                } label: {
                    Label(t("DIY 个性化编辑", "DIY editing"), systemImage: "pencil")
                }
                NavigationLink {
                    ThemeRecordsView(channel: channel)
                } label: {
                    Label(t("主题制作记录", "Theme records"), systemImage: "clock.arrow.circlepath")
                }
                NavigationLink {
                    ActivityLogView()
                } label: {
                    Label(t("操作记录", "Activity log"), systemImage: "list.bullet")
                }
            } header: {
                Text(t("DIY 与记录", "DIY & records"))
            }

            Section {
                VStack(spacing: 8) {
                    Text(t("签名状态：", "Signing status: ") + signingSummary.kind.title.value(for: language))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                    NavigationLink {
                        SigningView(embedsInNavigationStack: false)
                    } label: {
                        Text(t("连接与签名设置", "Connection & signing settings"))
                            .font(.footnote)
                            .frame(maxWidth: .infinity)
                            .multilineTextAlignment(.center)
                    }
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            } footer: {
                Text(t("没有证书不影响主题编辑和未签名 IPA 导出；签名材料可稍后补充。", "Missing certificates do not block theme editing or unsigned IPA export; signing material can be added later."))
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(appTitle)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: container.analysisStore.analyses.count) {
            extractedIcon = IPAIconExtractor.icon(for: channel, container: container)
        }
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

    private var appInfoSection: some View {
        Section {
            HStack(spacing: 14) {
                Group {
                    if let extractedIcon {
                        Image(uiImage: extractedIcon)
                            .resizable()
                            .scaledToFill()
                    } else {
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .fill(Color(.secondarySystemFill))
                            .overlay {
                                Text(channel == .qq ? "QQ" : t("微", "W"))
                                    .font(.headline)
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                            }
                    }
                }
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(appTitle)
                        .font(.headline)
                    Text(latestAnalysis?.version.map { "v\($0)" } ?? t("未导入 IPA", "No IPA imported"))
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                    Text(analysisStatus)
                        .font(.caption2)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
            }
            .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
        } header: {
            Text(t("应用信息", "App info"))
        } footer: {
            Text(extractedIcon == nil
                 ? t("未从已导入 IPA 中提取到散装 App 图标；这里显示占位图标，不使用仿制图标。", "No loose App icon was extracted from an imported IPA; this is a placeholder, not an imitation icon.")
                 : t("图标来自你导入的 IPA 包内 AppIcon 资源。", "The icon is extracted from the AppIcon resources in your imported IPA."))
        }
    }

    private var analysisStatus: String {
        guard let analysis = latestAnalysis else {
            return t("导入 IPA 后显示资源分析状态", "Import an IPA to see resource analysis status")
        }
        return t("IPA 分析：", "IPA analysis: ") + analysis.status.localizedTitle.value(for: language)
    }

    private var coreFunctionsSection: some View {
        Section {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                NavigationLink {
                    ThemeStudioView(initialChannel: channel)
                } label: {
                    functionTile(t("主题资源", "Theme resources"), icon: "paintpalette")
                }
                NavigationLink {
                    BubbleStudioView(initialChannel: channel)
                } label: {
                    functionTile(t("聊天气泡", "Chat bubbles"), icon: "bubble.left.and.bubble.right")
                }
                NavigationLink {
                    ThemeStudioView(initialChannel: channel)
                } label: {
                    functionTile(t("聊天背景", "Chat background"), icon: "photo")
                }
                NavigationLink {
                    IPAWorkbenchView()
                } label: {
                    functionTile(t("界面资源", "UI resources"), icon: "square.on.square")
                }
                Button {
                    var scheme = BeautyScheme(name: t("新的主题", "New theme"), channel: channel)
                    scheme.style = channel == .qq ? .qqBubble : .iosNative
                    editorScheme = scheme
                } label: {
                    functionTile(t("DIY 编辑", "DIY editor"), icon: "pencil")
                }
            }
            .padding(.vertical, 2)
        } header: {
            Text(t("核心美化功能", "Core theming"))
        } footer: {
            Text(t("功能入口只打开本应用的主题编辑和 IPA 处理；不会假装已修改目标 App。", "These entries open this app's theme editor and IPA tools; they do not pretend the target app is modified."))
        }
    }

    private func functionTile(_ title: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(GlassTheme.Palette.accent)
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(GlassTheme.Palette.textPrimary)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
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

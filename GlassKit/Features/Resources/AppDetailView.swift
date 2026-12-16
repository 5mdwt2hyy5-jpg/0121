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

    private var appTitle: String { channel == .wechat ? t("微信", "WeChat") : "QQ" }

    private var subtitle: String {
        channel == .qq
            ? t("个性化聊天体验与界面美化", "Personal chat experience and UI theming")
            : t("让日常交流拥有更多个性", "More personality in everyday chats")
    }

    private var bundleID: String { channel == .qq ? "com.tencent.mqq" : "com.tencent.xin" }

    private var latestAnalysis: IPAAnalysis? {
        container.analysisStore.analyses.first { $0.bundleIdentifier == bundleID }
    }

    private var schemes: [BeautyScheme] {
        container.beautyModel.schemes(for: channel)
    }

    private var signingSummary: SigningEnvironmentSummary {
        container.signingInspector.inspect()
    }

    var body: some View {
        List {
            appHeaderSection

            Section {
                Button {
                    var scheme = BeautyScheme(name: t("新的主题", "New theme"), channel: channel)
                    scheme.style = channel == .qq ? .qqBubble : .iosNative
                    editorScheme = scheme
                } label: {
                    Label(t("DIY 个性化编辑", "DIY editing"), systemImage: "pencil")
                }
                Button {
                    container.router.open(.files)
                } label: {
                    Label(t("导入 IPA 并修改", "Import IPA and modify"), systemImage: "doc.zipper")
                }
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Label(t("上传图片生成", "Generate from image"), systemImage: "photo.badge.plus")
                }
            } header: {
                Text(t("核心美化功能", "Core theming"))
            } footer: {
                Text(t("核心流程是导入已解密的 IPA 并修改真实资源；DIY 已移到最上方。没有 IPA 时可以先编辑和保存主题，但不会假装已修改目标 App。",
                       "The core flow is importing a decrypted IPA and modifying real resources; DIY is now first. Without an IPA you can still edit/save themes, but the target app is not claimed modified."))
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
                VStack(spacing: 8) {
                    Text(t("签名状态：", "Signing status: ") + signingSummary.kind.title.value(for: language))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                    NavigationLink {
                        ConnectionSettingsView(channel: channel)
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
                Text(t("未签名 IPA 的编辑和导出不需要证书；签名只在外部完成。", "Editing and exporting an unsigned IPA need no certificate; signing is done externally."))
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

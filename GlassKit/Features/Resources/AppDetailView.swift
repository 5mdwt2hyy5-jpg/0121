import SwiftUI
import UniformTypeIdentifiers
import UIKit

/// Independent detail page for WeChat or QQ. Each app has its own themes,
/// previews, editing, import/export and signing settings.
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

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var appTitle: String {
        channel == .wechat ? t("微信", "WeChat") : "QQ"
    }

    private var appIcon: String {
        channel == .qq ? "QQAppIcon" : "WeChatAppIcon"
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
                HStack(spacing: 14) {
                    Image(appIcon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 62, height: 62)
                        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(appTitle)
                            .font(.title3.weight(.semibold))
                        Text(t("本地主题与预览可用；实际应用需检测与处理。",
                               "Local themes and previews are ready; real application needs detection and processing."))
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                }
                .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
            }

            Section {
                ThemeDemoView(scheme: previewScheme)
                    .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))
            } header: {
                Text(t("完整效果预览", "Full effect preview"))
            } footer: {
                Text(t("预览使用本应用组件实时渲染；不代表目标 App 已经生效。", "The preview is rendered by this app's components; it does not mean the target app has been modified."))
            }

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
            } header: {
                Text(t("内置主题", "Built-in themes"))
            } footer: {
                Text(t("无需先导入 IPA 即可预览并保存；实际应用必须在满足条件后执行。", "You can preview and save without importing an IPA; real application requires the conditions to be met."))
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
                            HStack {
                                Text(scheme.trimmedName)
                                Spacer()
                                Text(scheme.channel.displayName.value(for: language))
                                    .font(.caption)
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                            }
                        }
                    }
                }
                Button {
                    var scheme = BeautyScheme(name: t("新的主题", "New theme"), channel: channel)
                    scheme.style = channel == .qq ? .qqBubble : .iosNative
                    editorScheme = scheme
                } label: {
                    Label(t("DIY 新建主题", "Create a DIY theme"), systemImage: "pencil")
                }
            } header: {
                Text(t("我的主题与 DIY", "My themes & DIY"))
            }

            Section {
                Button {
                    showImporter = true
                } label: {
                    Label(t("导入主题包", "Import theme package"), systemImage: "square.and.arrow.down")
                }
                Button {
                    exportLatestTheme()
                } label: {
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
                Text(t("独立导入与导出", "Independent import & export"))
            } footer: {
                Text(t("导入会保留原主题配置、图片和装饰素材；导出的是完整主题包，不含 IPA。",
                       "Import keeps the theme configuration, images and decorations; export is a theme package, not an IPA."))
            }

            Section {
                LabeledContent(t("签名状态", "Signing status"), value: signingSummary.kind.title.value(for: language))
                NavigationLink {
                    SigningView(embedsInNavigationStack: false)
                } label: {
                    Label(t("连接与签名设置", "Connection & signing settings"), systemImage: "signature")
                }
                NavigationLink {
                    CertificatesView()
                } label: {
                    Label(t("证书与描述文件", "Certificates & profiles"), systemImage: "checkmark.seal")
                }
                NavigationLink {
                    BackupView()
                } label: {
                    Label(t("原始设置与备份", "Original settings & backup"), systemImage: "externaldrive")
                }
                NavigationLink {
                    LicensesView()
                } label: {
                    Label(t("开源许可", "Open-source licenses"), systemImage: "doc.text")
                }
                if channel == .qq {
                    Text(t("iOS 沙盒不允许本应用直接读取或指定 QQ 的数据目录；只能处理你明确导入的 IPA 文件。",
                           "The iOS sandbox does not allow this app to read or designate QQ's data directory; only an IPA you explicitly import can be processed."))
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
            } header: {
                Text(t("连接与签名设置", "Connection & signing"))
            } footer: {
                Text(t("缺少签名材料会影响重新签名和安装，但不影响主题保存和本地预览。", "Missing signing material affects re-signing and installation, not theme saving or local preview."))
            }

            Section {
                NavigationLink {
                    ThemeRecordsView(channel: channel)
                } label: {
                    Label(t("主题制作记录", "Theme production records"), systemImage: "clock.arrow.circlepath")
                }
                NavigationLink {
                    ActivityLogView()
                } label: {
                    Label(t("操作记录", "Activity log"), systemImage: "list.bullet")
                }
                Button {
                    container.router.open(.files)
                } label: {
                    Label(t("去文件页处理 IPA", "Go to Files to process an IPA"), systemImage: "folder")
                }
            } header: {
                Text(t("记录与 IPA", "Records & IPA"))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(appTitle)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editorScheme) { scheme in
            NavigationStack {
                BeautySchemeEditorView(scheme: scheme, isNew: true)
            }
            .environment(container)
            .environment(container.settings)
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [UTType(filenameExtension: "glasstheme") ?? .data], allowsMultipleSelection: false) { result in
            handleImport(result)
        }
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

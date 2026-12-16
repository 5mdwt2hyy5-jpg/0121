import SwiftUI
import UniformTypeIdentifiers
import UIKit

/// Independent QQ/WeChat detail page in the dark glass reference style.
struct AppDetailView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    let channel: SocialChannel

    enum Segment: String, CaseIterable, Identifiable {
        case themes, records, settings
        var id: String { rawValue }
    }

    @State private var segment: Segment = .themes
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
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.11, blue: 0.19),
                    Color(red: 0.08, green: 0.09, blue: 0.13),
                    Color.black
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 18) {
                    header
                    warningBanner
                    segmentedControl
                    switch segment {
                    case .themes: themesContent
                    case .records: recordsContent
                    case .settings: settingsContent
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 30)
                .frame(maxWidth: GlassTheme.Layout.maxContentWidth)
                .frame(maxWidth: .infinity)
            }
        }
        .foregroundStyle(.white)
        .navigationTitle(appTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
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

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 10) {
            Image(appIcon)
                .resizable()
                .scaledToFit()
                .frame(width: 88, height: 88)
                .clipShape(RoundedRectangle(cornerRadius: 21, style: .continuous))
                .shadow(color: Color.black.opacity(0.45), radius: 18, y: 8)

            Text("\(appTitle) " + t("液态玻璃", "Liquid Glass"))
                .font(.system(size: 30, weight: .bold))
                .multilineTextAlignment(.center)

            Text(channel == .qq
                 ? t("按账号开启，缺失图标自动补齐", "Per-account setup, missing icons filled in")
                 : t("让日常交流多一点通透", "A clearer everyday conversation"))
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.62))
                .multilineTextAlignment(.center)

            HStack(spacing: 8) {
                chip(icon: "checkmark.seal", text: t("第 1 阶段适配", "Phase 1 adaptation"))
                chip(icon: "square.stack.3d.up", text: t("本地主题资源", "Local theme resources"))
            }
        }
        .padding(.top, 4)
    }

    private func chip(icon: String, text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.caption2)
            Text(text)
                .font(.caption2)
        }
        .foregroundStyle(.white.opacity(0.78))
        .padding(.horizontal, 11)
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.09), in: Capsule())
        .overlay(Capsule().strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5))
    }

    private var warningBanner: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(t("签名为：\(signingSummary.kind.title.value(for: language))。缺少 App Groups 等权限时，必须用保留权限的合法方式重新签名；本应用不伪造签名。",
                   "Signing: \(signingSummary.kind.title.value(for: language)). If App Groups or other permissions are missing, re-sign through a lawful method that preserves them; this app never forges signatures."))
                .font(.caption)
                .foregroundStyle(.orange.opacity(0.95))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Color.orange.opacity(0.13), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var segmentedControl: some View {
        HStack(spacing: 4) {
            ForEach(Segment.allCases) { item in
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) { segment = item }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: item == .themes ? "paintpalette" : (item == .records ? "clock" : "gearshape"))
                            .font(.caption)
                        Text(item == .themes ? t("主题", "Themes") : (item == .records ? t("记录", "Records") : t("设置", "Settings")))
                            .font(.caption.weight(.medium))
                    }
                    .foregroundStyle(segment == item ? .white : .white.opacity(0.62))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(segment == item ? GlassTheme.Palette.accent : Color.clear, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Color.white.opacity(0.08), in: Capsule())
        .overlay(Capsule().strokeBorder(Color.white.opacity(0.16), lineWidth: 0.6))
    }

    // MARK: - Themes

    private var themesContent: some View {
        VStack(spacing: 14) {
            glassPanel {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label(t("当前效果预览", "Current effect preview"), systemImage: "eye")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                    }
                    ThemeDemoView(scheme: previewScheme)
                }
                .padding(12)
            }

            if !schemes.isEmpty {
                glassPanel {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(t("我的主题", "My themes"), systemImage: "square.stack.3d.up")
                            .font(.subheadline.weight(.semibold))
                        ForEach(schemes) { scheme in
                            NavigationLink {
                                UserThemeDetailView(scheme: scheme)
                            } label: {
                                HStack {
                                    Circle()
                                        .fill(scheme.primaryHex.flatMap(Color.init(hex:)) ?? scheme.accent.color)
                                        .frame(width: 14, height: 14)
                                    Text(scheme.trimmedName)
                                        .font(.subheadline)
                                        .foregroundStyle(.white)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption2)
                                        .foregroundStyle(.white.opacity(0.45))
                                }
                                .padding(.vertical, 5)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(14)
                }
            }

            glassPanel {
                VStack(alignment: .leading, spacing: 10) {
                    Label(t("内置主题", "Built-in themes"), systemImage: "sparkles")
                        .font(.subheadline.weight(.semibold))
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
                                        .foregroundStyle(.white)
                                    Text(preset.detail.value(for: language))
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.55))
                                        .lineLimit(1)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption2)
                                    .foregroundStyle(.white.opacity(0.4))
                            }
                            .padding(.vertical, 7)
                        }
                        .buttonStyle(.plain)
                    }
                    Button {
                        var scheme = BeautyScheme(name: t("新的主题", "New theme"), channel: channel)
                        scheme.style = channel == .qq ? .qqBubble : .iosNative
                        editorScheme = scheme
                    } label: {
                        Label(t("DIY 新建主题", "Create a DIY theme"), systemImage: "pencil")
                            .frame(maxWidth: .infinity)
                    }
                    .glassButtonStyle(prominent: true)
                    .padding(.top, 4)
                }
                .padding(14)
            }

            glassPanel {
                VStack(alignment: .leading, spacing: 10) {
                    Label(t("导入与导出", "Import & export"), systemImage: "square.and.arrow.up")
                        .font(.subheadline.weight(.semibold))
                    Button { showImporter = true } label: {
                        Label(t("导入主题包", "Import theme package"), systemImage: "square.and.arrow.down")
                            .frame(maxWidth: .infinity)
                    }
                    .glassButtonStyle()
                    Button { exportLatestTheme() } label: {
                        Label(t("导出最近主题包", "Export latest theme package"), systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .glassButtonStyle()
                    if let exportURL {
                        ShareLink(item: exportURL) {
                            Label(t("分享导出的主题包", "Share exported theme"), systemImage: "link")
                        }
                    }
                    if let importMessage {
                        Text(importMessage).font(.caption).foregroundStyle(.green)
                    }
                    if let importError {
                        Text(importError).font(.caption).foregroundStyle(.red)
                    }
                    if let exportError {
                        Text(exportError).font(.caption).foregroundStyle(.red)
                    }
                }
                .padding(14)
            }

            accountCard
        }
    }

    // MARK: - Records & settings

    private var recordsContent: some View {
        VStack(spacing: 14) {
            glassPanel {
                VStack(alignment: .leading, spacing: 10) {
                    Label(t("主题制作记录", "Theme records"), systemImage: "paintpalette")
                        .font(.subheadline.weight(.semibold))
                    NavigationLink {
                        ThemeRecordsView(channel: channel)
                    } label: {
                        settingsRow(t("查看这个 App 的完整主题成果", "View full theme results for this app"), icon: "chevron.right")
                    }
                    NavigationLink {
                        ActivityLogView()
                    } label: {
                        settingsRow(t("操作记录", "Activity log"), icon: "chevron.right")
                    }
                    NavigationLink {
                        IPARecordsView()
                    } label: {
                        settingsRow(t("IPA 处理记录", "IPA processing records"), icon: "chevron.right")
                    }
                }
                .padding(14)
            }
        }
    }

    private var settingsContent: some View {
        VStack(spacing: 14) {
            glassPanel {
                VStack(alignment: .leading, spacing: 10) {
                    Label(t("连接与签名设置", "Connection & signing"), systemImage: "signature")
                        .font(.subheadline.weight(.semibold))
                    NavigationLink {
                        SigningView(embedsInNavigationStack: false)
                    } label: {
                        settingsRow(t("签名状态与权限检测", "Signing status & permissions"), icon: "chevron.right")
                    }
                    NavigationLink {
                        CertificatesView()
                    } label: {
                        settingsRow(t("证书与描述文件", "Certificates & profiles"), icon: "chevron.right")
                    }
                    NavigationLink {
                        BackupView()
                    } label: {
                        settingsRow(t("原始设置与备份", "Original settings & backup"), icon: "chevron.right")
                    }
                    NavigationLink {
                        LicensesView()
                    } label: {
                        settingsRow(t("开源许可", "Open-source licenses"), icon: "chevron.right")
                    }
                    if channel == .qq {
                        Text(t("iOS 沙盒不允许本应用读取或指定 QQ 数据目录，只能处理你明确导入的 IPA。",
                               "The iOS sandbox does not allow this app to read or designate QQ's data folder; only an explicitly imported IPA can be processed."))
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.55))
                    }
                }
                .padding(14)
            }

            glassPanel {
                VStack(alignment: .leading, spacing: 8) {
                    Label(t("IPA 处理", "IPA processing"), systemImage: "hammer")
                        .font(.subheadline.weight(.semibold))
                    Text(t("主题编辑不会自动修改 IPA。需要到文件页导入目标 IPA，再手动选择资源并重新封装；签名由外部工具完成。",
                           "Editing a theme does not modify an IPA. Import the target IPA in Files, choose resources and repack; signing is external."))
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.58))
                        .fixedSize(horizontal: false, vertical: true)
                    Button {
                        container.router.open(.files)
                    } label: {
                        Label(t("去文件页处理 IPA", "Go to Files to process an IPA"), systemImage: "folder")
                            .frame(maxWidth: .infinity)
                    }
                    .glassButtonStyle()
                }
                .padding(14)
            }
        }
    }

    private var accountCard: some View {
        glassPanel {
            VStack(spacing: 8) {
                Image(systemName: "person.crop.circle.badge.questionmark")
                    .font(.system(size: 30))
                    .foregroundStyle(.white.opacity(0.45))
                Text(t("还没有接入账号检测", "Account detection is not connected"))
                    .font(.subheadline.weight(.medium))
                Text(t("本应用不会读取或修改 \(appTitle) 的账号登录状态；主题只保存在本机。",
                       "This app does not read or modify \(appTitle) account login; themes stay on this device."))
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(18)
        }
    }

    // MARK: - Helpers

    private func glassPanel<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.11), lineWidth: 0.6)
            )
    }

    private func settingsRow(_ title: String, icon: String) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.white)
            Spacer()
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.4))
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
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

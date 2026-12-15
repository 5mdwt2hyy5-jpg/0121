import PhotosUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// Each item describes a real client adaptation. None of them is active today;
/// the detail screen says so explicitly and links to the matching risk.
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
        case .chat, .tabBar, .search, .profile: "client-binary"
        case .launch: "client-binary"
        }
    }
}

struct BeautyView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    @State private var channel: SocialChannel = .wechat
    @State private var editorRoute: BeautyEditorRoute?
    @State private var pendingDeletion: BeautyScheme?
    @State private var detailScheme: BeautyScheme?
    @State private var showSchemeImporter = false
    @State private var exportURL: URL?
    @State private var importedCount: Int?
    @State private var importError: String?
    @State private var photoItem: PhotosPickerItem?
    @State private var imageDraft: ImageThemeDraft?
    @State private var packageURL: URL?
    @State private var packageStatus: String?
    @State private var packageError: String?
    @State private var showPackageImporter = false

    private var l10n: L10n { settings.l10n }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xl) {
                    RiskNoticeBanner(text: l10n.t(.riskBanner))
                    channelPicker
                    IPACard(channel: channel)
                    quickActionsSection
                    schemesSection
                    previewSection
                    adaptationSection
                    assetsSection
                    clientSection
                    importExportSection
                }
                .padding(.horizontal, GlassTheme.Layout.contentPadding)
                .padding(.top, GlassTheme.Spacing.xs)
                .padding(.bottom, GlassTheme.Spacing.xl)
                .frame(maxWidth: GlassTheme.Layout.maxContentWidth, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .overlay(alignment: .bottomTrailing) {
                FloatingGlassButton(
                    symbolName: "plus",
                    accessibilityLabel: l10n.t(.beautyNewScheme)
                ) {
                    editorRoute = .new(channel)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 18)
            }
            .background(ScreenBackground())
            .navigationTitle(l10n.t(.beautyTitle))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Image(systemName: "eyedropper")
                    }
                    .accessibilityLabel(l10n.t(.beautyFromImage))
                }
            }
            .onChange(of: photoItem?.itemIdentifier) { _, _ in
                guard let item = photoItem else { return }
                makeThemeFromImage(item)
            }
            .sheet(item: $imageDraft) { draft in
                NavigationStack {
                    ImageThemeSheet(draft: draft, channel: channel)
                }
            }
            .sheet(item: $detailScheme) { scheme in
                NavigationStack {
                    UserThemeDetailView(scheme: scheme)
                }
                .environment(container)
                .environment(container.settings)
            }
            .sheet(item: $editorRoute) { route in
                NavigationStack {
                    switch route {
                    case .new(let channel):
                        BeautySchemeEditorView(scheme: .newDraft(channel: channel), isNew: true)
                    case .edit(let scheme):
                        BeautySchemeEditorView(scheme: scheme, isNew: false)
                    case .preview(let scheme):
                        BeautyFullPreviewView(scheme: scheme)
                    }
                }
                .environment(container)
                .environment(container.settings)
            }
            .fileImporter(
                isPresented: $showSchemeImporter,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    guard let url = urls.first else { return }
                    importSchemes(from: url)
                case .failure(let error):
                    importError = error.localizedDescription
                }
            }
            .fileImporter(
                isPresented: $showPackageImporter,
                allowedContentTypes: [UTType(filenameExtension: "glasstheme") ?? .data],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    guard let url = urls.first else { return }
                    importThemePackage(from: url)
                case .failure(let error):
                    packageError = error.localizedDescription
                }
            }
            .alert(
                l10n.t(.beautyDeleteConfirmTitle),
                isPresented: Binding(
                    get: { pendingDeletion != nil },
                    set: { if !$0 { pendingDeletion = nil } }
                ),
                presenting: pendingDeletion
            ) { scheme in
                Button(l10n.t(.commonDelete), role: .destructive) {
                    container.beautyModel.delete(scheme)
                    pendingDeletion = nil
                }
                Button(l10n.t(.commonCancel), role: .cancel) {
                    pendingDeletion = nil
                }
            } message: { _ in
                Text(l10n.t(.beautyDeleteConfirmMessage))
            }
        }
    }

    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: settings.language)
    }

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: t("快捷操作", "Quick actions"))
            HStack(spacing: 10) {
                Button {
                    editorRoute = .new(channel)
                } label: {
                    Label(l10n.t(.beautyNewScheme), systemImage: "plus")
                        .frame(maxWidth: .infinity)
                }
                .glassButtonStyle(prominent: true)

                PhotosPicker(selection: $photoItem, matching: .images) {
                    Label(t("图片生成", "From image"), systemImage: "wand.and.stars")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            HStack(spacing: 10) {
                NavigationLink {
                    AdaptationView(scheme: previewScheme)
                } label: {
                    Label(t("适配检测", "Adaptation"), systemImage: "checkmark.shield")
                        .frame(maxWidth: .infinity)
                }
                .glassButtonStyle()

                Button {
                    container.router.open(.resources)
                } label: {
                    Label(t("插件与素材", "Plugins & assets"), systemImage: "square.stack.3d.up")
                        .frame(maxWidth: .infinity)
                }
                .glassButtonStyle()
            }
            NavigationLink {
                BubbleStudioView()
            } label: {
                Label(t("气泡工坊", "Bubble studio"), systemImage: "bubble.left.and.bubble.right")
                    .frame(maxWidth: .infinity)
            }
            .glassButtonStyle()
        }
    }

    private var channelPicker: some View {
        Picker(selection: $channel) {
            ForEach(SocialChannel.allCases) { channel in
                Text(channel.displayName.value(for: settings.language)).tag(channel)
            }
        } label: {
            Text(l10n.t(.beautySchemeChannel))
        }
        .pickerStyle(.segmented)
    }

    private var schemesSection: some View {
        let schemes = container.beautyModel.schemes(for: channel)

        return VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            SectionHeader(
                title: l10n.t(.beautyMySchemes),
                subtitle: TargetAdapters.adapter(for: channel).notes.first?.value(for: settings.language)
            )

            GlassCard {
                if schemes.isEmpty {
                    VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
                        EmptyStateView(
                            systemImage: "paintpalette",
                            title: l10n.t(.beautySchemesEmptyTitle),
                            message: l10n.t(.beautySchemesEmptyMessage)
                        )
                        Button {
                            editorRoute = .new(channel)
                        } label: {
                            Label(l10n.t(.beautyNewScheme), systemImage: "plus")
                                .font(.subheadline)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(GlassTheme.Palette.accent)
                    }
                } else {
                    VStack(spacing: GlassTheme.Spacing.sm) {
                        ForEach(schemes) { scheme in
                            schemeRow(scheme)
                            if scheme.id != schemes.last?.id {
                                DividerLine()
                            }
                        }
                    }
                }
            }
        }
    }

    private func schemeRow(_ scheme: BeautyScheme) -> some View {
        Button {
            editorRoute = .edit(scheme)
        } label: {
            HStack(spacing: GlassTheme.Spacing.sm) {
                Circle()
                    .fill(scheme.primaryHex.flatMap(Color.init(hex:)) ?? scheme.accent.color)
                    .frame(width: 12, height: 12)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text(scheme.trimmedName)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(GlassTheme.Palette.textPrimary)
                        if scheme.isFavorite {
                            Image(systemName: "star.fill")
                                .font(.caption2)
                                .foregroundStyle(GlassTheme.Palette.warning)
                        }
                    }
                    Text(String(format: l10n.t(.beautySchemeUpdated), scheme.updatedAt.formatted(date: .abbreviated, time: .shortened)))
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
                Spacer(minLength: GlassTheme.Spacing.sm)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(GlassTheme.Palette.textTertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                editorRoute = .edit(scheme)
            } label: {
                Label(l10n.t(.commonEdit), systemImage: "pencil")
            }
            Button {
                detailScheme = scheme
            } label: {
                Label(t("详情与检测", "Details & check"), systemImage: "checkmark.shield")
            }
            Button {
                toggleFavorite(scheme)
            } label: {
                Label(
                    scheme.isFavorite ? l10n.t(.beautyUnfavorite) : l10n.t(.beautyFavorite),
                    systemImage: scheme.isFavorite ? "star.slash" : "star"
                )
            }
            Button(role: .destructive) {
                pendingDeletion = scheme
            } label: {
                Label(l10n.t(.commonDelete), systemImage: "trash")
            }
        }
    }

    private func toggleFavorite(_ scheme: BeautyScheme) {
        var copy = scheme
        copy.isFavorite.toggle()
        _ = container.beautyModel.save(copy)
    }

    private func makeThemeFromImage(_ item: PhotosPickerItem) {
        Task {
            defer { photoItem = nil }
            guard let data = try? await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else { return }
            let variants = ThemeImageGenerator.variants(from: image)
            guard !variants.isEmpty else { return }
            imageDraft = ImageThemeDraft(
                name: "\(l10n.t(.beautyFromImage)) \(Date().formatted(date: .numeric, time: .shortened))",
                variants: variants
            )
        }
    }

    private var previewSection: some View {
        let scheme = previewScheme

        return VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            SectionHeader(title: l10n.t(.beautyPreviewBadge))
            BeautyPreviewCard(scheme: scheme)
            Button {
                editorRoute = .preview(scheme)
            } label: {
                Label(l10n.t(.beautyFullPreview), systemImage: "rectangle.expand.vertical")
                    .font(.subheadline)
            }
            .buttonStyle(.bordered)
            .tint(GlassTheme.Palette.accent)

            Text(l10n.t(.beautyPreviewCaption))
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var previewScheme: BeautyScheme {
        container.beautyModel.schemes(for: channel).first
            ?? BeautyScheme(name: "", channel: channel)
    }

    private var assetsSection: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            SectionHeader(title: l10n.t(.beautyAssetsSection))
            GlassCard {
                NavigationLink {
                    AssetLibraryView()
                } label: {
                    HStack(spacing: GlassTheme.Spacing.sm) {
                        Image(systemName: "photo.on.rectangle")
                            .foregroundStyle(GlassTheme.Palette.accent)
                            .frame(width: 24)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(l10n.t(.beautyAssetsSection))
                                .font(.subheadline)
                                .foregroundStyle(GlassTheme.Palette.textPrimary)
                            Text(assetSummary)
                                .font(.caption)
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                        Spacer(minLength: GlassTheme.Spacing.sm)
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GlassTheme.Palette.textTertiary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var assetSummary: String {
        let wallpapers = container.assetLibrary.assets(for: .wallpaper).count
        let icons = container.assetLibrary.assets(for: .icon).count
        return "\(l10n.t(.beautyAssetKindWallpaper)) \(wallpapers) · \(l10n.t(.beautyAssetKindIcon)) \(icons)"
    }

    private var clientSection: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            SectionHeader(title: l10n.t(.beautyClientSection), subtitle: l10n.t(.beautyClientFootnote))
            GlassCard {
                VStack(spacing: GlassTheme.Spacing.sm) {
                    ForEach(ClientAdaptationArea.allCases) { area in
                        NavigationLink {
                            ClientAdaptationDetailView(area: area)
                        } label: {
                            HStack(spacing: GlassTheme.Spacing.sm) {
                                Text(area.title.value(for: settings.language))
                                    .font(.subheadline)
                                    .foregroundStyle(GlassTheme.Palette.textPrimary)
                                Spacer(minLength: GlassTheme.Spacing.sm)
                                StatusPill(text: l10n.t(.beautyClientStatusNeedsPlugin), tone: .warning)
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(GlassTheme.Palette.textTertiary)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if area.id != ClientAdaptationArea.allCases.last?.id {
                            DividerLine()
                        }
                    }
                }
            }
        }
    }

    private var adaptationSection: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            SectionHeader(title: l10n.t(.adaptationTitle), subtitle: l10n.t(.adaptationManualDisclaimer))
            GlassCard {
                NavigationLink {
                    AdaptationView(scheme: previewScheme)
                } label: {
                    HStack(spacing: GlassTheme.Spacing.sm) {
                        Image(systemName: "checklist")
                            .foregroundStyle(GlassTheme.Palette.accent)
                            .frame(width: 24)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(l10n.t(.adaptationTitle))
                                .font(.subheadline)
                                .foregroundStyle(GlassTheme.Palette.textPrimary)
                            Text(l10n.t(.adaptationCapabilities))
                                .font(.caption)
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                        Spacer(minLength: GlassTheme.Spacing.sm)
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GlassTheme.Palette.textTertiary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var importExportSection: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            SectionHeader(title: l10n.t(.beautyExportSection))

            GlassCard {
                VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
                    Button {
                        exportAllSchemes()
                    } label: {
                        Label(l10n.t(.beautyExportAll), systemImage: "square.and.arrow.up")
                            .font(.subheadline)
                    }
                    .buttonStyle(.bordered)
                    .tint(GlassTheme.Palette.accent)

                    if let exportURL {
                        ShareLink(item: exportURL) {
                            Label(l10n.t(.beautyExportReady), systemImage: "doc.text")
                                .font(.caption)
                        }
                    }

                    DividerLine()

                    Button {
                        showSchemeImporter = true
                    } label: {
                        Label(l10n.t(.beautyImportSchemes), systemImage: "square.and.arrow.down")
                            .font(.subheadline)
                    }
                    .buttonStyle(.bordered)
                    .tint(GlassTheme.Palette.accent)

                    if let importedCount {
                        Text(String(format: l10n.t(.beautyImportSuccess), importedCount))
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.success)
                    }

                    if let importError {
                        Text(importError)
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.danger)
                    }

                    DividerLine()

                    Button {
                        exportThemePackage()
                    } label: {
                        Label("导出当前主题包", systemImage: "shippingbox")
                            .font(.subheadline)
                    }
                    .buttonStyle(.bordered)
                    .tint(GlassTheme.Palette.accent)

                    if let packageURL {
                        ShareLink(item: packageURL) {
                            Label("保存 .glasstheme 文件", systemImage: "doc.zipper")
                                .font(.caption)
                        }
                    }

                    Button {
                        showPackageImporter = true
                    } label: {
                        Label("导入主题包", systemImage: "shippingbox.and.arrow.backward")
                            .font(.subheadline)
                    }
                    .buttonStyle(.bordered)
                    .tint(GlassTheme.Palette.accent)

                    if let packageStatus {
                        Text(packageStatus)
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.success)
                    }

                    if let packageError {
                        Text(packageError)
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.danger)
                    }
                }
            }

            Text(l10n.t(.beautyExportNote))
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var appVersionString: String {
        (container.bundle.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "—"
    }

    private func exportThemePackage() {
        do {
            let exported = try ThemePackageService().export(
                scheme: previewScheme,
                assetLibrary: container.assetLibrary,
                appVersion: appVersionString
            )
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(exported.fileName)
            try exported.data.write(to: url, options: .atomic)
            packageURL = url
            packageStatus = "已生成 \(exported.fileName)"
            packageError = nil
        } catch {
            packageError = error.localizedDescription
            packageStatus = nil
        }
    }

    private func importThemePackage(from url: URL) {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer { if didAccess { url.stopAccessingSecurityScopedResource() } }

        do {
            let data = try Data(contentsOf: url)
            let scheme = try ThemePackageService().readPackage(data: data, assetLibrary: container.assetLibrary)
            _ = container.beautyModel.save(scheme)
            channel = scheme.channel
            packageStatus = "已导入 \(scheme.trimmedName)"
            packageError = nil
        } catch {
            packageError = error.localizedDescription
            packageStatus = nil
        }
    }

    private func exportAllSchemes() {
        do {
            exportURL = try container.schemeDocumentService.writeExportFile(schemes: container.beautyModel.allSchemes)
            importError = nil
        } catch let error as AppError {
            importError = error.localizedDescription
        } catch {
            importError = l10n.t(.errorPersistence)
        }
    }

    private func importSchemes(from url: URL) {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didAccess { url.stopAccessingSecurityScopedResource() }
        }

        do {
            let data = try Data(contentsOf: url)
            let schemes = try container.schemeDocumentService.decode(data)
            let count = container.beautyModel.importSchemes(schemes)
            importedCount = count
            importError = nil
        } catch let error as AppError {
            importError = error.localizedDescription
            importedCount = nil
        } catch {
            importError = l10n.t(.errorInvalidScheme)
            importedCount = nil
        }
    }
}

enum BeautyEditorRoute: Identifiable {
    case new(SocialChannel)
    case edit(BeautyScheme)
    case preview(BeautyScheme)

    var id: String {
        switch self {
        case .new(let channel): "new-\(channel.rawValue)"
        case .edit(let scheme): scheme.id.uuidString
        case .preview(let scheme): "preview-\(scheme.id.uuidString)"
        }
    }
}

struct ClientAdaptationDetailView: View {
    @Environment(AppSettings.self) private var settings
    let area: ClientAdaptationArea

    private var l10n: L10n { settings.l10n }

    var body: some View {
        List {
            Section {
                HStack(alignment: .firstTextBaseline) {
                    Text(area.title.value(for: settings.language))
                        .font(.headline)
                    Spacer(minLength: GlassTheme.Spacing.sm)
                    StatusPill(text: l10n.t(.beautyClientStatusNeedsPlugin), tone: .warning)
                }
                Text(area.detail.value(for: settings.language))
                    .font(.footnote)
            }

            Section {
                RiskNoticeBanner(text: l10n.t(.riskBanner))
            }

            Section {
                Text(l10n.t(.beautyClientFootnote))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(area.title.value(for: settings.language))
        .navigationBarTitleDisplayMode(.inline)
    }
}

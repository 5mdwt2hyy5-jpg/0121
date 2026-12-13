import SwiftUI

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
                zhHans: "聊天界面的气泡颜色、字体、圆角与背景属于客户端界面资源。要真正改变它，需要在微信进程内加载受支持的兼容插件，或使用你自己的客户端修改方案；GlassKit 目前只能预览外观。",
                en: "Bubble colours, fonts, corner radii and the background belong to the client's own UI resources. Changing them for real requires a supported compatibility plugin loaded inside WeChat, or your own client modification. GlassKit can only preview the look today."
            )
        case .tabBar:
            LocalizedText(
                zhHans: "客户端底栏由微信自己绘制，第三方应用无法替换。GlassKit 的预览只展示配色方案，不会影响微信的底栏。",
                en: "The client tab bar is drawn by WeChat itself and cannot be replaced by another app. GlassKit's preview only shows the palette; it never affects WeChat's bar."
            )
        case .search:
            LocalizedText(
                zhHans: "搜索页的圆角与背景同样属于客户端资源，需要插件适配；GlassKit 不做任何注入。",
                en: "The search screen's corners and background are also client resources that need plugin adaptation. GlassKit performs no injection."
            )
        case .profile:
            LocalizedText(
                zhHans: "个人资料页包含头像、背景图与文字样式。GlassKit 可以生成配套素材，但应用素材仍然依赖客户端修改能力。",
                en: "The profile screen combines avatar, background image and typography. GlassKit can produce matching assets, but applying them still depends on client modification."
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

    private var l10n: L10n { settings.l10n }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xl) {
                    channelPicker
                    schemesSection
                    previewSection
                    clientSection
                    importExportSection
                }
                .padding(.horizontal, GlassTheme.Layout.contentPadding)
                .padding(.top, GlassTheme.Spacing.xs)
                .padding(.bottom, GlassTheme.Spacing.xl)
                .frame(maxWidth: GlassTheme.Layout.maxContentWidth, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .background(ScreenBackground())
            .navigationTitle(l10n.t(.beautyTitle))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editorRoute = .new(channel)
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel(l10n.t(.beautyNewScheme))
                }
            }
            .sheet(item: $editorRoute) { route in
                NavigationStack {
                    switch route {
                    case .new(let channel):
                        BeautySchemeEditorView(scheme: .newDraft(channel: channel), isNew: true)
                    case .edit(let scheme):
                        BeautySchemeEditorView(scheme: scheme, isNew: false)
                    }
                }
                .environment(container)
                .environment(container.settings)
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
            SectionHeader(title: l10n.t(.beautyMySchemes))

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
                        .buttonStyle(.bordered)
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
                    .fill(scheme.accent.color)
                    .frame(width: 12, height: 12)
                VStack(alignment: .leading, spacing: 2) {
                    Text(scheme.trimmedName)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(GlassTheme.Palette.textPrimary)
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
            Button(role: .destructive) {
                pendingDeletion = scheme
            } label: {
                Label(l10n.t(.commonDelete), systemImage: "trash")
            }
        }
    }

    private var previewSection: some View {
        let scheme = container.beautyModel.schemes(for: channel).first
            ?? BeautyScheme(name: "", channel: channel)

        return VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            SectionHeader(title: l10n.t(.beautyPreviewBadge))
            BeautyPreviewCard(scheme: scheme)
            Text(l10n.t(.beautyPreviewCaption))
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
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

    private var importExportSection: some View {
        GlassCard {
            PlannedFeatureNote(
                title: l10n.t(.beautyImportExportTitle),
                detail: l10n.t(.beautyImportExportNote),
                stage: l10n.t(.stageTwo)
            )
        }
    }
}

enum BeautyEditorRoute: Identifiable {
    case new(SocialChannel)
    case edit(BeautyScheme)

    var id: String {
        switch self {
        case .new(let channel): "new-\(channel.rawValue)"
        case .edit(let scheme): scheme.id.uuidString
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
                if let risk = RiskCatalog.item(id: area.relatedRiskID) {
                    NavigationLink {
                        RiskDetailView(item: risk)
                    } label: {
                        HStack {
                            Text(risk.title.value(for: settings.language))
                                .font(.subheadline)
                            Spacer()
                            StatusPill(
                                text: risk.level.localizedTitle.value(for: settings.language),
                                tone: risk.level.pillTone
                            )
                        }
                    }
                }
            } header: {
                Text(l10n.t(.riskTitle))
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

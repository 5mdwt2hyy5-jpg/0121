import SwiftUI

/// Unified resource hub. Themes, plugins and image assets are distinct sections
/// so the same item is never listed twice. Everything shown comes from the
/// local library or the bundled preset catalog.
struct ResourcesView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    enum Segment: String, CaseIterable, Identifiable {
        case themes
        case plugins
        case assets

        var id: String { rawValue }

        func title(_ t: (String, String) -> String) -> String {
            switch self {
            case .themes: t("主题", "Themes")
            case .plugins: t("插件", "Plugins")
            case .assets: t("素材", "Assets")
            }
        }
    }

    @State private var segment: Segment = .themes
    @State private var showPluginManager = false

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker(t("资源类型", "Resource type"), selection: $segment) {
                        ForEach(Segment.allCases) { item in
                            Text(item.title(t)).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                }

                switch segment {
                case .themes:
                    themesSection
                case .plugins:
                    pluginsSection
                case .assets:
                    assetsSection
                }
            }
            .scrollContentBackground(.hidden)
            .background(ScreenBackground())
            .navigationTitle(t("资源", "Resources"))
        }
        .sheet(isPresented: $showPluginManager) {
            PluginsView()
        }
    }

    // MARK: - Themes

    private var themesSection: some View {
        Group {
            Section {
                ForEach(ThemePresetCatalog.all) { preset in
                    presetRow(preset)
                }
            } header: {
                Text(t("内置主题", "Built-in themes"))
            } footer: {
                Text(t("内置主题是本地配置，可自由编辑；不会下载任何云端内容。",
                       "Built-in themes are local configurations you can edit; nothing is downloaded."))
            }

            Section {
                Button {
                    container.router.open(.beauty)
                } label: {
                    HStack {
                        Label(t("我的主题", "My themes"), systemImage: "paintpalette")
                        Spacer()
                        Text("\(container.beautyModel.allSchemes.count)")
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GlassTheme.Palette.textTertiary)
                    }
                }
            }
        }
    }

    private func presetRow(_ preset: ThemePreset) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: preset.style.symbolName)
                .font(.title3)
                .foregroundStyle(Color(hex: preset.primaryHex) ?? GlassTheme.Palette.accent)
                .frame(width: 34, height: 34)
                .background((Color(hex: preset.primaryHex) ?? GlassTheme.Palette.accent).opacity(0.10), in: RoundedRectangle(cornerRadius: 9, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(preset.name.value(for: language))
                    .font(.subheadline.weight(.medium))
                Text(preset.detail.value(for: language))
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            Menu {
                ForEach(SocialChannel.allCases) { channel in
                    Button(channel.displayName.value(for: language)) {
                        apply(preset, to: channel)
                    }
                }
            } label: {
                Text(t("使用", "Use"))
                    .font(.subheadline.weight(.medium))
            }
            .buttonStyle(.bordered)
        }
        .padding(.vertical, 2)
    }

    private func apply(_ preset: ThemePreset, to channel: SocialChannel) {
        var scheme = preset.scheme(channel: channel, language: language)
        scheme.name = preset.name.value(for: language)
        _ = container.beautyModel.save(scheme)
        container.router.open(.beauty)
    }

    // MARK: - Plugins

    private var pluginsSection: some View {
        Section {
            if container.pluginLibrary.records.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Label(t("还没有导入插件", "No plugins imported"), systemImage: "puzzlepiece.extension")
                        .font(.headline)
                    Text(t("插件只保存本地清单与包文件，不会自动加载或注入。",
                           "Plugins stay as local manifests and packages; nothing is loaded or injected."))
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                    Button(t("管理插件", "Manage plugins")) { showPluginManager = true }
                        .buttonStyle(.bordered)
                }
                .padding(.vertical, 4)
            } else {
                HStack {
                    Label(t("已导入插件", "Imported plugins"), systemImage: "puzzlepiece.extension")
                    Spacer()
                    Text("\(container.pluginLibrary.records.count)")
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
                Button(t("管理插件", "Manage plugins")) { showPluginManager = true }
            }
        } header: {
            Text(t("插件", "Plugins"))
        }
    }

    // MARK: - Assets

    private var assetsSection: some View {
        Section {
            assetRow(.wallpaper, symbol: "photo")
            assetRow(.icon, symbol: "app.badge")
            assetRow(.bubble, symbol: "bubble.left")
            assetRow(.sticker, symbol: "face.smiling")
        } header: {
            Text(t("本地素材", "Local assets"))
        } footer: {
            Text(t("素材只保存在本机，可在主题编辑器中引用。",
                   "Assets are stored locally and can be referenced from the theme editor."))
        }
    }

    private func assetRow(_ kind: BeautyAssetKind, symbol: String) -> some View {
        HStack {
            Label(kind.localizedTitle.value(for: language), systemImage: symbol)
            Spacer()
            Text("\(container.assetLibrary.assets(for: kind).count)")
                .foregroundStyle(GlassTheme.Palette.textSecondary)
        }
    }
}

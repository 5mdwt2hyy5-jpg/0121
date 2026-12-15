import SwiftUI

/// Unified resource hub. Themes, plugins and image assets are distinct sections
/// so the same item is never listed twice. Everything shown comes from the
/// local library or the bundled preset catalog.
struct ResourcesView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    enum Segment: String, CaseIterable, Identifiable {
        case themes
        case bubbles
        case plugins
        case assets

        var id: String { rawValue }

        func title(_ t: (String, String) -> String) -> String {
            switch self {
            case .themes: t("主题", "Themes")
            case .bubbles: t("气泡", "Bubbles")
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
                    IPACard()
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                } header: {
                    Text(t("IPA 文件", "IPA file"))
                } footer: {
                    Text(t("导入后可分析、替换图片并导出；安装需由爱思等工具重签完成，本应用不能直接安装 IPA。",
                           "Import to analyse, replace images and export; installation needs re-signing in 爱思 or another tool. This app cannot install an IPA directly."))
                }

                Section {
                    NavigationLink {
                        CapabilityMatrixView()
                    } label: {
                        Label(t("能力与权限矩阵", "Capability & permission matrix"), systemImage: "tablecells")
                    }
                } header: {
                    Text(t("真实能力", "Real capabilities"))
                } footer: {
                    Text(t("只显示已验证状态；未验证的能力不会标记为已支持。", "Only verified states are shown; unverified capabilities are never marked supported."))
                }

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
                case .bubbles:
                    bubbleThemesSection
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
                    NavigationLink {
                        ThemeDetailView(preset: preset)
                    } label: {
                        presetRow(preset)
                    }
                }
            } header: {
                Text(t("内置主题", "Built-in themes"))
            } footer: {
                Text(t("内置主题是本地配置，可自由编辑；不会下载任何云端内容。",
                       "Built-in themes are local configurations you can edit; nothing is downloaded."))
            }

            Section {
                if container.beautyModel.allSchemes.isEmpty {
                    Button {
                        container.router.open(.beauty)
                    } label: {
                        Label(t("还没有我的主题，去美化创建", "No saved themes yet; create one in Beauty"), systemImage: "paintpalette")
                    }
                } else {
                    ForEach(container.beautyModel.allSchemes.prefix(5)) { scheme in
                        NavigationLink {
                            UserThemeDetailView(scheme: scheme)
                        } label: {
                            HStack {
                                Circle()
                                    .fill(scheme.primaryHex.flatMap(Color.init(hex:)) ?? scheme.accent.color)
                                    .frame(width: 10, height: 10)
                                Text(scheme.trimmedName)
                                    .font(.subheadline)
                                Spacer()
                                Text(scheme.channel.displayName.value(for: language))
                                    .font(.caption)
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                            }
                        }
                    }
                    Button {
                        container.router.open(.beauty)
                    } label: {
                        Label(t("在美化中管理全部", "Manage all in Beauty"), systemImage: "arrow.up.right.square")
                    }
                }
            } header: {
                Text(t("我的主题", "My themes"))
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

        }
        .padding(.vertical, 2)
    }

    // MARK: - Plugins

    private var bubbleThemesSection: some View {
        Group {
            Section {
                NavigationLink {
                    BubbleStudioView()
                } label: {
                    Label(t("打开气泡工坊", "Open Bubble Studio"), systemImage: "bubble.left.and.bubble.right")
                }
            } header: {
                Text(t("气泡工坊", "Bubble Studio"))
            } footer: {
                Text(t("气泡工坊是本地制作与预览入口：不需要 IPA、证书或描述文件。实际应用前仍需检测对应平台能力。",
                       "Bubble Studio is the local authoring and preview entry: no IPA, certificate or profile is required. Applying still needs a platform capability check."))
            }

            Section {
                ForEach(BubbleCatalog.all) { item in
                    NavigationLink {
                        BubbleStudioView(initialDesignID: item.id)
                    } label: {
                        HStack(spacing: 12) {
                            BubbleRenderer(
                                text: t("你好", "Hello"),
                                scheme: BubbleCatalog.scheme(from: item, channel: .wechat, language: language),
                                incoming: true,
                                animate: false,
                                scale: 0.8
                            )
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name.value(for: language))
                                    .font(.subheadline)
                                Text(item.category.value(for: language))
                                    .font(.caption)
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                            }
                        }
                    }
                }
            } header: {
                Text(t("内置气泡主题", "Built-in bubble themes"))
            } footer: {
                Text(t("微信、QQ 的可用气泡不同；进入工坊后按目标 App 过滤。抖音没有聊天气泡。",
                       "Available bubbles differ between WeChat and QQ; Studio filters by target app. Douyin has no chat bubbles."))
            }
        }
    }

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
                        .glassButtonStyle()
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

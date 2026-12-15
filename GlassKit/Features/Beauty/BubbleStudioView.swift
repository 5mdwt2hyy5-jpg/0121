import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
import UIKit

/// Local bubble workshop. It never reads IPA files, certificates or profiles.
struct BubbleStudioView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    @State private var channel: SocialChannel = .wechat
    @State private var design: BubbleDesign = BubbleCatalog.all[0]
    @State private var darkPreview = false
    @State private var animated = true
    @State private var scenario: BubbleScenario = .mixed
    @State private var editorScheme: BeautyScheme?
    @State private var message: String?
    @State private var showDetection = false
    @State private var referenceItem: PhotosPickerItem?
    @State private var showReferenceImporter = false
    @State private var analyzingReference = false
    @State private var referenceResult: ReferenceBubbleAnalysis?
    @State private var referenceError: String?

    init(initialDesignID: String? = nil) {
        if let initialDesignID, let item = BubbleCatalog.design(id: initialDesignID) {
            _design = State(initialValue: item)
        }
    }

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var scheme: BeautyScheme {
        BubbleCatalog.scheme(from: design, channel: channel, language: language)
    }

    private var adapter: any TargetAdapter { TargetAdapters.adapter(for: channel) }
    private var supportsBubbles: Bool { adapter.supportedCapabilities.contains(.bubbleStyle) }
    private var supportsGlass: Bool { adapter.supportedCapabilities.contains(.glassMaterial) }

    var body: some View {
        List {
            Section {
                Picker(t("目标 App", "Target app"), selection: $channel) {
                    ForEach(SocialChannel.allCases) { item in
                        Text(item.displayName.value(for: language)).tag(item)
                    }
                }
                .pickerStyle(.segmented)

                InteractiveAppPreview(
                    channel: channel,
                    scheme: scheme,
                    scenario: scenario,
                    dark: darkPreview,
                    animated: animated,
                    language: language
                )
                .frame(height: 380)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)

                if !supportsBubbles {
                    Text(t("该 App 没有聊天界面或适配器不支持气泡，只展示整体界面预览；不会出现气泡编辑项。",
                           "This app has no chat UI or its adapter does not support bubbles, so only the overall interface is previewed; bubble controls are hidden."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.warning)
                }

                Picker(t("消息长度", "Message length"), selection: $scenario) {
                    ForEach(BubbleScenario.allCases) { item in
                        Text(item.title(language)).tag(item)
                    }
                }
                .pickerStyle(.segmented)

                Toggle(t("动态预览", "Animated preview"), isOn: $animated)
                Toggle(t("深色背景", "Dark background"), isOn: $darkPreview)

                Button {
                    editorScheme = scheme
                } label: {
                    Label(t("编辑这个气泡", "Edit this bubble"), systemImage: "pencil")
                }
                Button {
                    design = BubbleCatalog.random()
                } label: {
                    Label(t("随机组合", "Random combination"), systemImage: "shuffle")
                }
            } header: {
                Text(t("实时预览", "Live preview"))
            } footer: {
                Text(t("演示使用真实组件按主题数据绘制；不需要 IPA、证书或描述文件。动态效果只在本应用内播放。",
                       "The demo is rendered by real components from theme data; no IPA, certificate or profile is required. Animations play inside this app only."))
            }
            Section {
                PhotosPicker(selection: $referenceItem, matching: .images) {
                    Label(t("选择参考图（相册）", "Choose reference (Photos)"), systemImage: "photo")
                }
                Button {
                    showReferenceImporter = true
                } label: {
                    Label(t("从文件选择参考图", "Choose reference from Files"), systemImage: "folder")
                }
                if analyzingReference {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text(t("本地分析中…", "Analysing locally…"))
                            .font(.caption)
                    }
                }
                if let referenceError {
                    Text(referenceError)
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.danger)
                }
            } header: {
                Text(t("参考图生成气泡", "Generate a bubble from a reference"))
            } footer: {
                Text(t("本地前景抠图 + 颜色聚类，生成可编辑方案；不会把完整截图当主题。会给出实际测得的匹配度，不保证 90 分，也不上传图片。",
                       "On-device subject cutout + colour clustering to produce an editable scheme; the full screenshot is not used as the theme. The actual measured match is shown, 90 is not guaranteed and nothing is uploaded."))
            }

            Section {
                Button {
                    showDetection = true
                } label: {
                    Label(t("检测当前气泡能否应用", "Check whether this bubble can be applied"), systemImage: "checkmark.shield")
                }
                if let message {
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.success)
                }
            } header: {
                Text(t("实际应用", "Applying for real"))
            } footer: {
                Text(t("预览、编辑、保存不需要 IPA 或证书。真正应用前会检测：需要目标 IPA、主题图片，以及受支持的插件或适配方式；没有这些时只会保留本地方案。",
                       "Previewing, editing and saving need no IPA or certificate. Before applying, detection checks for the target IPA, theme images and a supported plugin or adaptation; without them the scheme stays local."))
            }

            if !container.beautyModel.allSchemes.isEmpty {
                Section {
                    ForEach(container.beautyModel.allSchemes.filter { $0.channel == channel }.prefix(4)) { scheme in
                        Button {
                            editorScheme = scheme
                        } label: {
                            HStack {
                                BubbleRenderer(
                                    text: t("我的气泡", "My bubble"),
                                    scheme: scheme,
                                    incoming: true,
                                    scale: 0.85
                                )
                                Spacer()
                                Text(scheme.trimmedName)
                                    .font(.subheadline)
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(GlassTheme.Palette.textTertiary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text(t("最近使用 / 我的气泡", "Recent / my bubbles"))
                }
            }

            ForEach(categories, id: \.self) { category in
                Section {
                    ForEach(designs(in: category)) { item in
                        Button {
                            design = item
                        } label: {
                            HStack(spacing: 12) {
                                BubbleRenderer(
                                    text: t("你好呀", "Hello"),
                                    scheme: BubbleCatalog.scheme(from: item, channel: channel, language: language),
                                    incoming: true,
                                    animate: false,
                                    scale: 0.85
                                )
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name.value(for: language))
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(GlassTheme.Palette.textPrimary)
                                    Text(item.shape.localizedTitle.value(for: language))
                                        .font(.caption)
                                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                                }
                                Spacer()
                                if design.id == item.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(GlassTheme.Palette.accent)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button {
                                editorScheme = BubbleCatalog.scheme(from: item, channel: channel, language: language)
                            } label: {
                                Label(t("编辑", "Edit"), systemImage: "pencil")
                            }
                        }
                    }
                } header: {
                    Text(category.value(for: language))
                }
            }

            Section {
                NavigationLink {
                    AssetLibraryView()
                } label: {
                    Label(t("本地素材", "Local assets"), systemImage: "photo.on.rectangle")
                }
            } header: {
                Text(t("素材", "Assets"))
            } footer: {
                Text(t("内置气泡全部离线可用；也可以导入自己的图片素材。",
                       "Built-in bubbles work offline; you can also import your own image assets."))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("气泡工坊", "Bubble studio"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showDetection) {
            ThemeDetectionView(scheme: scheme, themeTitle: design.name.value(for: language))
        }
        .sheet(item: $editorScheme, onDismiss: {
            if editorScheme == nil {
                message = t("已关闭编辑。预览与保存都不会自动应用到微信或 QQ；实际应用前请检测。",
                            "Editing closed. Preview and saving never apply to WeChat or QQ automatically; run detection before applying.")
            }
        }) { scheme in
            NavigationStack {
                BeautySchemeEditorView(scheme: scheme, isNew: true)
            }
            .environment(container)
            .environment(container.settings)
        }
        .sheet(item: $referenceResult) { result in
            ReferenceAnalysisSheet(result: result) { scheme in
                editorScheme = scheme
            }
        }
        .fileImporter(isPresented: $showReferenceImporter, allowedContentTypes: [.image]) { result in
            switch result {
            case .success(let url):
                let scoped = url.startAccessingSecurityScopedResource()
                defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                    analyseReference(image, name: url.lastPathComponent)
                } else {
                    referenceError = ReferenceBubbleError.unreadableImage.localizedDescription
                }
            case .failure(let error):
                referenceError = error.localizedDescription
            }
        }
        .onChange(of: referenceItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    analyseReference(image, name: "参考图")
                } else {
                    referenceError = ReferenceBubbleError.unreadableImage.localizedDescription
                }
            }
        }
    }

    private func analyseReference(_ image: UIImage, name: String) {
        analyzingReference = true
        referenceError = nil
        do {
            referenceResult = try ReferenceBubbleAnalyzer.analyze(
                image: image,
                sourceName: name,
                channel: channel,
                language: language,
                assetLibrary: container.assetLibrary
            )
        } catch {
            referenceError = error.localizedDescription
        }
        analyzingReference = false
    }

    private func designs(in category: LocalizedText) -> [BubbleDesign] {
        guard supportsBubbles else { return [] }
        return BubbleCatalog.all.filter { item in
            item.category == category && (supportsGlass || !item.glass)
        }
    }

    private var categories: [LocalizedText] {
        guard supportsBubbles else { return [] }
        var seen: [LocalizedText] = []
        for item in BubbleCatalog.all where !seen.contains(item.category) {
            seen.append(item.category)
        }
        return seen
    }
}

enum BubbleScenario: String, CaseIterable, Identifiable {
    case mixed
    case short
    case long
    case multiline
    case continuous

    var id: String { rawValue }

    func title(_ language: AppLanguage) -> String {
        switch self {
        case .mixed: LocalizedText(zhHans: "混合", en: "Mixed").value(for: language)
        case .short: LocalizedText(zhHans: "短消息", en: "Short").value(for: language)
        case .long: LocalizedText(zhHans: "长消息", en: "Long").value(for: language)
        case .multiline: LocalizedText(zhHans: "多行", en: "Multiline").value(for: language)
        case .continuous: LocalizedText(zhHans: "连续聊天", en: "Conversation").value(for: language)
        }
    }
}

/// Shared chat mock used by the bubble studio. Everything is drawn locally from
/// the theme; no external image or network access is involved.
struct BubbleChatPreview: View {
    @Environment(AppSettings.self) private var settings
    let scheme: BeautyScheme
    let scenario: BubbleScenario
    let dark: Bool
    let animated: Bool

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var background: Color {
        dark ? Color(red: 0.09, green: 0.10, blue: 0.12) : Color(red: 0.95, green: 0.96, blue: 0.98)
    }

    private var surface: Color {
        dark ? Color.white.opacity(0.10) : Color.white
    }

    private var textColor: Color {
        dark ? Color.white : Color(red: 0.10, green: 0.11, blue: 0.13)
    }

    private var navigationColor: Color {
        scheme.navigationHex.flatMap(Color.init(hex:)) ?? scheme.accent.color
    }

    private var messages: [(String, Bool)] {
        let short: [(String, Bool)] = [
            (t("在吗？", "You there?"), true),
            (t("在的。", "Yes."), false),
            (t("新消息", "New message"), true)
        ]
        let long: [(String, Bool)] = [
            (t("这是一条比较长的消息，用来检查文字换行时气泡是否仍然保持圆角、边距和方向正确。",
               "This is a longer message used to check that the bubble keeps its corners, padding and direction when the text wraps."), true),
            (t("收到，长消息不会被拉伸变形。", "Got it; long messages do not stretch the bubble."), false)
        ]
        let multiline: [(String, Bool)] = [
            ("第一行\n第二行\n第三行", true),
            (t("多行文字与装饰保持间距。", "Multiline text keeps spacing from decorations."), false)
        ]
        let continuous: [(String, Bool)] = [
            (t("第一条", "First"), true),
            (t("第二条", "Second"), true),
            (t("第三条", "Third"), false),
            (t("第四条", "Fourth"), false),
            (t("第五条", "Fifth"), true)
        ]
        switch scenario {
        case .mixed: return short + long
        case .short: return short
        case .long: return long
        case .multiline: return multiline
        case .continuous: return continuous
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(t("模拟聊天", "Mock chat"))
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text(dark ? t("深色", "Dark") : t("浅色", "Light"))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(navigationColor.opacity(dark ? 0.25 : 0.12))

            VStack(alignment: .leading, spacing: 10) {
                ForEach(messages.indices, id: \.self) { index in
                    HStack(alignment: .bottom, spacing: 6) {
                        if messages[index].1 {
                            bubble(messages[index].0, incoming: true)
                            Spacer(minLength: 30)
                        } else {
                            Spacer(minLength: 30)
                            bubble(messages[index].0, incoming: false)
                        }
                    }
                }
            }
            .padding(12)
            .frame(maxHeight: 210, alignment: .top)

            Spacer(minLength: 0)

            HStack {
                Text(t("输入消息…", "Message…"))
                    .font(.caption)
                    .foregroundStyle(textColor.opacity(0.45))
                Spacer()
                Image(systemName: "arrow.up.circle.fill")
                    .foregroundStyle(scheme.accent.color)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(surface.opacity(0.9), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .padding(10)
        }
        .frame(height: 310)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(dark ? Color.white.opacity(0.12) : Color.black.opacity(0.06), lineWidth: 0.5)
        )
    }

    private func bubble(_ text: String, incoming: Bool) -> some View {
        BubbleRenderer(text: text, scheme: scheme, incoming: incoming, animate: animated)
    }
}

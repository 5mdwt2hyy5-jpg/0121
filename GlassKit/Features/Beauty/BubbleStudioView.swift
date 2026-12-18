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
    @State private var editorScheme: BeautyScheme?
    @State private var message: String?
    @State private var showDetection = false
    @State private var referenceItem: PhotosPickerItem?
    @State private var showReferenceImporter = false
    @State private var analyzingReference = false
    @State private var referenceResult: ReferenceBubbleAnalysis?
    @State private var referenceError: String?
    @State private var showAIPlayground = false
    @State private var aiPrompt = ""
    @State private var aiError: String?

    init(initialDesignID: String? = nil, initialChannel: SocialChannel = .wechat) {
        _channel = State(initialValue: initialChannel)
        let available = BubbleCatalog.designs(for: initialChannel)
        if let initialDesignID,
           let item = BubbleCatalog.design(id: initialDesignID),
           available.contains(where: { $0.id == item.id }) {
            _design = State(initialValue: item)
        } else {
            _design = State(initialValue: available.first ?? BubbleCatalog.all[0])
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
    private var supportsBubbles: Bool { channel == .douyin || adapter.supportedCapabilities.contains(.bubbleStyle) }
    private var supportsGlass: Bool { adapter.supportedCapabilities.contains(.glassMaterial) }

    var body: some View {
        List {
            Section {
                BubbleComponentPreview(
                    scheme: scheme,
                    dark: darkPreview,
                    animated: animated
                )
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)

                if !supportsBubbles {
                    Text(t("该 App 没有聊天界面或适配器不支持气泡，只展示气泡组件；不会出现气泡编辑项。",
                           "This app has no chat UI or its adapter does not support bubbles, so only the bubble component is shown; bubble controls are hidden."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.warning)
                }

                Toggle(t("动态预览", "Animated preview"), isOn: $animated)
                Toggle(t("深色背景", "Dark background"), isOn: $darkPreview)

                Button {
                    editorScheme = scheme
                } label: {
                    Label(t("编辑这个气泡", "Edit this bubble"), systemImage: "pencil")
                }
                Button {
                    design = BubbleCatalog.random(for: channel)
                } label: {
                    Label(t("随机组合", "Random combination"), systemImage: "shuffle")
                }
            } header: {
                Text(t("实时预览", "Live preview"))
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
            }

            if #available(iOS 18.2, *) {
                Section {
                    TextField(t("描述主题（可选）", "Theme description (optional)"), text: $aiPrompt)
                    Button {
                        showAIPlayground = true
                    } label: {
                        Label(t("使用系统 AI 生成背景", "Generate background with system AI"), systemImage: "sparkles")
                    }
                    if let aiError {
                        Text(aiError)
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.danger)
                    }
                } header: {
                    Text(t("AI 生成（系统模型）", "AI generation (system model)"))
                }
            }

            IPAComponentResourcesSection(kind: .bubble, channel: channel)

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

            Section {
                NavigationLink {
                    BubbleStyleGalleryView(channel: channel, selectedDesignID: design.id) { item in
                        design = item
                    }
                } label: {
                    HStack {
                        Label(t("内置风格", "Built-in styles"), systemImage: "square.grid.2x2")
                        Spacer()
                        Text(design.name.value(for: language))
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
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
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t(channel == .douyin ? "抖音气泡" : "聊天气泡", channel == .douyin ? "Douyin bubbles" : "Chat bubbles"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showDetection) {
            ThemeDetectionView(scheme: scheme, themeTitle: design.name.value(for: language))
        }
        .sheet(item: $editorScheme, onDismiss: {
            if editorScheme == nil {
                message = t("已关闭编辑。预览与保存不会自动应用到目标 App；实际应用前请检测。",
                            "Editing closed. Preview and saving never apply to the target app automatically; run detection before applying.")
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
        .modifier(AIPlaygroundSheetModifier(isPresented: $showAIPlayground, prompt: aiPrompt) { url in
            handleAIImage(url)
        })
    }

    private func handleAIImage(_ url: URL) {
        guard let image = UIImage(contentsOfFile: url.path) else {
            aiError = ReferenceBubbleError.unreadableImage.localizedDescription
            return
        }
        analyzingReference = true
        aiError = nil
        do {
            let wallpaper = try? container.assetLibrary.importImage(
                data: image.pngData() ?? Data(),
                kind: .wallpaper,
                originalName: "ai-background.png"
            )
            let result = try ReferenceBubbleAnalyzer.analyze(
                image: image,
                sourceName: "AI背景",
                channel: channel,
                language: language,
                assetLibrary: container.assetLibrary
            )
            var scheme = result.scheme
            if let wallpaper { scheme.backgroundAssetID = wallpaper.id }
            referenceResult = ReferenceBubbleAnalysis(
                scheme: scheme,
                score: result.score,
                method: result.method,
                palette: result.palette,
                cutoutAvailable: result.cutoutAvailable,
                note: result.note
            )
        } catch {
            aiError = error.localizedDescription
        }
        analyzingReference = false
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

}


/// Shared chat mock used by the bubble studio. Everything is drawn locally from
/// the theme; no external image or network access is involved.

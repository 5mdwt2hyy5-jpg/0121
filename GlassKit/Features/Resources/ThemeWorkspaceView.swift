import SwiftUI
import UIKit

/// One consolidated customization workspace. The five previous top-level
/// cards now live inside this single page instead of separate duplicate pages.
struct ThemeWorkspaceView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    let channel: SocialChannel

    @State private var editorScheme: BeautyScheme?

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        List {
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
                                Text(preset.detail.value(for: language))
                                    .font(.caption)
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
            } header: {
                Text(t("主题资源", "Theme resources"))
            } footer: {
                Text(t("不需要先导入 IPA 就能预览；主题保存后仍可在文件页对 IPA 修改资源。", "You can preview without importing an IPA; after saving, resources can still be changed in the IPA workflow."))
            }

            Section {
                NavigationLink {
                    BubbleStudioView(initialChannel: channel)
                } label: {
                    Label(t("聊天气泡", "Chat bubbles"), systemImage: "bubble.left.and.bubble.right")
                }
                NavigationLink {
                    ThemeStudioView(initialChannel: channel)
                } label: {
                    Label(t("聊天背景", "Chat background"), systemImage: "photo")
                }
                NavigationLink {
                    AssetLibraryView()
                } label: {
                    Label(t("本地素材", "Local assets"), systemImage: "photo.on.rectangle")
                }
            } header: {
                Text(t("气泡与背景", "Bubbles & background"))
            } footer: {
                Text(t("气泡编辑和预览只在本应用内生效；写入目标 IPA 需要在 IPA 处理页选择真实资源路径。", "Bubble editing and preview are local; writing into a target IPA requires choosing real resource paths in IPA processing."))
            }

            Section {
                NavigationLink {
                    IPAWorkbenchView()
                } label: {
                    Label(t("界面资源", "UI resources"), systemImage: "square.on.square")
                }
            } header: {
                Text(t("界面资源", "UI resources"))
            } footer: {
                Text(t("当前真实处理范围是散装 PNG/JPEG；Assets.car 和客户端代码不在当前修改能力内。", "The current real scope is loose PNG/JPEG; Assets.car and client code are outside the current modification capability."))
            }

            Section {
                Button {
                    var scheme = BeautyScheme(name: t("新的主题", "New theme"), channel: channel)
                    scheme.style = channel == .qq ? .qqBubble : .iosNative
                    editorScheme = scheme
                } label: {
                    Label(t("DIY 个性化编辑", "DIY editing"), systemImage: "pencil")
                }
            } header: {
                Text(t("DIY", "DIY"))
            }

            Section {
                NavigationLink {
                    ThemeRecordsView(channel: channel)
                } label: {
                    Label(t("主题制作记录", "Theme records"), systemImage: "clock.arrow.circlepath")
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(t("自定义", "Customize"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editorScheme) { scheme in
            NavigationStack {
                BeautySchemeEditorView(scheme: scheme, isNew: true)
            }
            .environment(container)
            .environment(container.settings)
        }
    }
}

/// Shows the actual image resources written into the latest modified IPA.
/// It does not claim to be a screenshot of WeChat/QQ's chat UI.
struct IPAEffectPreviewView: View {
    @Environment(AppContainer.self) private var container
    let channel: SocialChannel

    struct PreviewImage: Identifiable {
        let id = UUID()
        let path: String
        let image: UIImage
    }

    @State private var previews: [PreviewImage] = []
    @State private var status: String?

    private var bundleID: String { channel == .qq ? "com.tencent.mqq" : "com.tencent.xin" }

    private var latestResult: IPAProcessResult? {
        guard let analysis = container.analysisStore.analyses.first(where: { $0.bundleIdentifier == bundleID }) else { return nil }
        return container.ipaProcessRecordStore.records.first { $0.sourceFileName == analysis.fileName }
    }

    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: container.settings.language)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let result = latestResult {
                Text(result.outputFileName)
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                    .lineLimit(1)
                if previews.isEmpty {
                    Text(t("已修改 IPA，但没有可展示的替换图片。", "The IPA was modified, but there is no replaced image to show."))
                        .font(.caption2)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                } else {
                    HStack(spacing: 10) {
                        ForEach(previews) { item in
                            VStack(alignment: .leading, spacing: 3) {
                                Image(uiImage: item.image)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxWidth: 120, maxHeight: 72)
                                Text(item.path)
                                    .font(.system(size: 8).monospaced())
                                    .foregroundStyle(GlassTheme.Palette.textTertiary)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
                Text(t("这是修改后 IPA 内的实际图片资源，不是目标 App 聊天界面截图。", "These are actual image resources inside the modified IPA, not a screenshot of the target app."))
                    .font(.caption2)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } else {
                Text(t("导入 IPA 并完成资源替换后，在这里显示 IPA 内实际写入的资源图片。", "Import an IPA and complete a resource replacement to show the actual resources written into the IPA."))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }
            if let status {
                Text(status).font(.caption2).foregroundStyle(GlassTheme.Palette.textTertiary)
            }
        }
        .task(id: latestResult?.id) {
            loadPreviews()
        }
    }

    private func loadPreviews() {
        previews = []
        guard let result = latestResult else { return }
        guard let archive = try? ZipArchive(data: Data(contentsOf: result.outputURL)) else {
            status = t("无法读取修改后的 IPA。", "Could not read the modified IPA.")
            return
        }
        for path in result.replacedPaths.prefix(2) {
            guard let entry = archive.entry(path: path),
                  let data = try? archive.data(for: entry, limit: 8 * 1024 * 1024),
                  let image = UIImage(data: data) else { continue }
            previews.append(PreviewImage(path: path, image: image))
        }
    }
}

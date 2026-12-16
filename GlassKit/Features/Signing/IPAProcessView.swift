import PhotosUI
import SwiftUI
import UIKit

/// Whitelisted image replacement inside an imported IPA. The output is a new,
/// unsigned IPA; signing is still done by the user in 爱思.
struct IPAProcessView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    let analysis: IPAAnalysis

    @State private var inventory: [IPAImageEntry] = []
    @State private var selected: IPAImageEntry?
    @State private var photoItem: PhotosPickerItem?
    @State private var isProcessing = false
    @State private var result: IPAProcessResult?
    @State private var errorMessage: String?
    @State private var isLoading = true

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var sourceURL: URL? {
        container.ipaAnalysisService.storedFileURL(for: analysis)
    }

    private var analysisChannel: SocialChannel {
        switch analysis.bundleIdentifier {
        case "com.tencent.xin": return .wechat
        case "com.tencent.mqq": return .qq
        case "com.ss.iphone.ugc.Aweme", "com.ss.iphone.ugc.aweme": return .douyin
        default: return .custom
        }
    }

    private var bubbleAudit: BubbleResourceAuditResult {
        BubbleResourceAudit.audit(
            channel: analysisChannel,
            bundleID: analysis.bundleIdentifier,
            entries: inventory,
            hasAssetsCar: analysis.hasAssetsCar
        )
    }

    var body: some View {
        List {
            Section {
                LabeledContent(t("源文件", "Source"), value: analysis.fileName)
                if let bundle = analysis.bundleIdentifier {
                    LabeledContent("Bundle ID", value: bundle)
                    LabeledContent(t("识别应用", "Recognized app"), value: recognizedApp(bundle))
                }
                if let version = analysis.version {
                    LabeledContent(t("版本", "Version"), value: version)
                }
                if sourceURL == nil {
                    Text(t("原始 IPA 副本已被清理，无法处理。请重新导入。",
                           "The stored IPA copy is gone. Import it again to process."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.danger)
                }
                if analysis.hasAssetsCar == true {
                    Text(t("该 IPA 的桌面图标由 Assets.car 管理；替换 AppIcon*.png 不保证生效。", "The home icon is managed by Assets.car; replacing AppIcon*.png is not guaranteed to take effect."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.warning)
                }
            } header: {
                Text(t("处理对象", "Target"))
            } footer: {
                Text(t("只替换 Payload 内的 PNG/JPEG 图片；不修改 Info.plist、二进制或 Assets.car。输出一定未签名，需要爱思重签。",
                       "Only PNG/JPEG files inside Payload are replaced. Info.plist, the binary and Assets.car are never modified. The output is always unsigned and must be re-signed in 爱思."))
            }

            if !isLoading {
                Section {
                    Text(bubbleAudit.summary)
                        .font(.footnote)
                    ForEach(bubbleAudit.candidates) { candidate in
                        Button {
                            if let entry = inventory.first(where: { $0.path == candidate.path }) {
                                selected = entry
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(candidate.path)
                                    .font(.caption)
                                    .lineLimit(2)
                                Text("\(candidate.side) · \(candidate.confidence)")
                                    .font(.caption2)
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    ForEach(bubbleAudit.blockers, id: \.self) { blocker in
                        Text(blocker)
                            .font(.caption2)
                            .foregroundStyle(GlassTheme.Palette.warning)
                    }
                } header: {
                    Text(t("气泡资源检查", "Bubble resource check"))
                } footer: {
                    Text(t("候选路径只是按文件名匹配，不能证明是 QQ/微信实际加载的聊天气泡；Assets.car、代码绘制、数据目录主题包和远程资源均不在本页替换范围内。",
                           "Candidate paths are filename heuristics and do not prove they are the chat bubbles QQ/WeChat actually load; Assets.car, code-drawn bubbles, data-folder themes and remote resources are outside this page."))
                }
            }

            Section {
                if isLoading {
                    HStack {
                        ProgressView()
                        Text(t("正在读取图片资源…", "Reading image resources…"))
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                } else if inventory.isEmpty {
                    Text(t("这个 IPA 里没有可直接替换的 PNG/JPEG 图片。",
                           "This IPA has no directly replaceable PNG/JPEG files."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                } else {
                    ForEach(inventory) { entry in
                        Button {
                            selected = entry
                        } label: {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: entry.fileName.hasPrefix("AppIcon") ? "app.badge" : "photo")
                                    .foregroundStyle(GlassTheme.Palette.accent)
                                    .frame(width: 22)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.fileName)
                                        .font(.subheadline)
                                        .lineLimit(1)
                                    Text(subtitle(entry))
                                        .font(.caption2)
                                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                                        .lineLimit(1)
                                }
                                Spacer()
                                if selected?.path == entry.path {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(GlassTheme.Palette.accent)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            } header: {
                Text(t("可替换图片", "Replaceable images"))
            }

            if let selected {
                Section {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label(
                            t("选择图片替换 \(selected.fileName)", "Choose a replacement for \(selected.fileName)"),
                            systemImage: "photo.badge.plus"
                        )
                    }
                    .disabled(isProcessing)

                    Menu {
                        ForEach(container.beautyModel.allSchemes) { scheme in
                            if let id = scheme.leftBubbleImageID,
                               let asset = container.assetLibrary.asset(id: id),
                               let image = container.assetLibrary.image(for: asset) {
                                Button("\(scheme.trimmedName) · " + t("左气泡", "Left bubble")) {
                                    applyThemeImage(image, target: selected)
                                }
                            }
                            if let id = scheme.rightBubbleImageID,
                               let asset = container.assetLibrary.asset(id: id),
                               let image = container.assetLibrary.image(for: asset) {
                                Button("\(scheme.trimmedName) · " + t("右气泡", "Right bubble")) {
                                    applyThemeImage(image, target: selected)
                                }
                            }
                        }
                        ForEach(container.beautyModel.allSchemes) { scheme in
                            Button("\(scheme.trimmedName) · " + t("生成左气泡背景", "Generate left bubble background")) {
                                applyGeneratedBubble(scheme, side: .left, target: selected)
                            }
                            Button("\(scheme.trimmedName) · " + t("生成右气泡背景", "Generate right bubble background")) {
                                applyGeneratedBubble(scheme, side: .right, target: selected)
                            }
                        }
                    } label: {
                        Label(t("从主题生成并替换气泡", "Generate and replace from a theme"), systemImage: "paintpalette")
                    }
                    .disabled(isProcessing)

                    if isProcessing {
                        HStack {
                            ProgressView()
                            Text(t("正在重打包…", "Repacking…"))
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(GlassTheme.Palette.danger)
                    }
                } header: {
                    Text(t("替换", "Replace"))
                } footer: {
                    Text(t("图片会自动缩放到原文件尺寸，避免尺寸不符。",
                           "The image is resized to the original pixel dimensions."))
                }
            }

            if let result {
                Section {
                    LabeledContent(t("输出文件", "Output"), value: result.outputFileName)
                    LabeledContent(t("签名状态", "Signing"), value: t("未签名（需外部重签）", "Unsigned (needs external signing)"))
                    LabeledContent(t("替换数量", "Replaced"), value: "\(result.replacedPaths.count)")
                    LabeledContent(t("移除签名文件", "Signature files removed"), value: "\(result.removedSignatureFiles.count)")
                    VStack(alignment: .leading, spacing: 4) {
                        Text("SHA-256")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                        Text(result.beforeSHA256)
                            .font(.caption2.monospaced())
                            .lineLimit(1)
                        Text(result.afterSHA256)
                            .font(.caption2.monospaced())
                            .lineLimit(1)
                    }
                    ShareLink(item: result.outputURL) {
                        Label(t("导出处理后的 IPA", "Export processed IPA"), systemImage: "square.and.arrow.up")
                    }
                    ForEach(result.warnings, id: \.self) { warning in
                        Text(warning)
                            .font(.caption2)
                            .foregroundStyle(GlassTheme.Palette.warning)
                    }
                } header: {
                    Text(t("处理结果", "Result"))
                } footer: {
                    Text(t("校验值不同说明文件确实发生了变化；这不代表签名有效。",
                           "Different checksums prove the file changed; they do not mean the signature is valid."))
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("处理 IPA", "Process IPA"))
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadInventory()
        }
        .onChange(of: photoItem?.itemIdentifier) { _, _ in
            guard let item = photoItem, let selected else { return }
            handlePicked(item, target: selected)
        }
    }

    private func recognizedApp(_ bundle: String) -> String {
        switch bundle {
        case "com.tencent.xin": return t("微信", "WeChat")
        case "com.tencent.mqq": return "QQ"
        case "com.ss.iphone.ugc.Aweme", "com.ss.iphone.ugc.aweme": return t("抖音（已移除入口）", "Douyin (entry removed)")
        default: return t("未识别的应用", "Unrecognized app")
        }
    }

    private func applyGeneratedBubble(_ scheme: BeautyScheme, side: BubbleResourceSide, target: IPAImageEntry) {
        guard let resource = BubbleResourceGenerator.generate(
            scheme: scheme,
            side: side,
            assetLibrary: container.assetLibrary
        ) else {
            errorMessage = t("无法生成气泡 PNG。", "Could not generate the bubble PNG.")
            return
        }
        Task { await process(path: target.path, imageData: resource.data) }
    }

    private func applyThemeImage(_ image: UIImage, target: IPAImageEntry) {
        guard let data = image.pngData() else {
            errorMessage = t("主题图片无法编码。", "Theme image could not be encoded.")
            return
        }
        Task { await process(path: target.path, imageData: data) }
    }

    private func subtitle(_ entry: IPAImageEntry) -> String {
        let size = ByteCountFormatter.string(fromByteCount: Int64(entry.byteCount), countStyle: .file)
        let dimensions = entry.pixelWidth > 0 ? "\(entry.pixelWidth)×\(entry.pixelHeight) · " : ""
        return "\(dimensions)\(size) · \(entry.path)"
    }

    private func loadInventory() async {
        guard let sourceURL else {
            isLoading = false
            return
        }
        do {
            inventory = try await container.ipaProcessingService.inventory(sourceURL: sourceURL)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func handlePicked(_ item: PhotosPickerItem, target: IPAImageEntry) {
        Task {
            guard let data = try? await item.loadTransferable(type: Data.self) else { return }
            await process(path: target.path, imageData: data)
        }
    }

    private func process(path: String, imageData: Data) async {
        guard let sourceURL else { return }
        isProcessing = true
        errorMessage = nil
        defer {
            isProcessing = false
            photoItem = nil
        }
        do {
            let processed = try await container.ipaProcessingService.process(
                sourceURL: sourceURL,
                mutations: [IPAMutation(path: path, data: imageData)]
            )
            result = processed
            container.ipaProcessRecordStore.add(processed)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

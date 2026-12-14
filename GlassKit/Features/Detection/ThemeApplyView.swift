import SwiftUI
import UIKit

/// Applies the only operation the current engine really supports: replacing an
/// image resource and repacking the IPA. The output stays unsigned and is
/// verified structurally, not cryptographically.
struct ThemeApplyView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    let scheme: BeautyScheme
    let analysis: IPAAnalysis
    let report: DetectionReport

    @State private var inventory: [IPAImageEntry] = []
    @State private var selectedPath: String?
    @State private var isWorking = false
    @State private var result: IPAProcessResult?
    @State private var verification: String?
    @State private var errorMessage: String?

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var sourceURL: URL? {
        container.ipaAnalysisService.storedFileURL(for: analysis)
    }

    private var themeImage: UIImage? {
        if let id = scheme.iconAssetID, let asset = container.assetLibrary.asset(id: id) {
            return container.assetLibrary.image(for: asset)
        }
        if let id = scheme.backgroundAssetID, let asset = container.assetLibrary.asset(id: id) {
            return container.assetLibrary.image(for: asset)
        }
        return nil
    }

    var body: some View {
        List {
            Section {
                LabeledContent(t("主题", "Theme"), value: scheme.name)
                LabeledContent(t("目标", "Target"), value: scheme.channel.displayName.value(for: language))
                LabeledContent(t("IPA", "IPA"), value: analysis.fileName)
                LabeledContent(t("规则", "Rule"), value: "\(report.ruleID) · \(report.ruleVersion)")
                Text(t("只替换图片资源；颜色、气泡和字体不会应用。输出未签名。",
                       "Only image resources are replaced; colours, bubbles and fonts are not applied. The output is unsigned."))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.warning)
                if analysis.hasAssetsCar == true {
                    Text(t("该 IPA 使用 Assets.car 管理图标，替换 AppIcon*.png 不保证改变桌面图标；其他散装图片仍可替换。",
                           "This IPA manages its icon through Assets.car; replacing AppIcon*.png does not guarantee a new home icon. Other loose images can still be replaced."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.warning)
                } else {
                    Text(t("未发现 Assets.car：图标以散装文件存在，可按白名单替换。",
                           "No Assets.car found: icons are loose files and can be replaced under the whitelist."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
            } header: {
                Text(t("处理内容", "What will be processed"))
            }

            if let themeImage {
                Section {
                    HStack(spacing: 12) {
                        Image(uiImage: themeImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 56, height: 56)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        VStack(alignment: .leading, spacing: 3) {
                            Text(scheme.iconAssetID != nil ? t("使用主题图标", "Using theme icon") : t("使用主题壁纸", "Using theme wallpaper"))
                                .font(.subheadline.weight(.medium))
                            Text(t("会自动缩放到目标图片的像素尺寸。", "It is resized to the target image dimensions."))
                                .font(.caption)
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                    }
                } header: {
                    Text(t("替换素材", "Replacement asset"))
                }
            } else {
                Section {
                    Text(t("该主题没有图标或壁纸图片，无法执行图片替换。请先在主题编辑器中添加图片，然后重新检测。",
                           "This theme has no icon or wallpaper, so image replacement cannot run. Add an image in the editor and check again."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.danger)
                }
            }

            Section {
                if inventory.isEmpty {
                    Text(t("没有找到可替换的图片。", "No replaceable images were found."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                } else {
                    Picker(t("目标文件", "Target file"), selection: Binding(
                        get: { selectedPath ?? inventory.first?.path ?? "" },
                        set: { selectedPath = $0 }
                    )) {
                        ForEach(inventory) { entry in
                            Text(entry.fileName).tag(entry.path)
                        }
                    }
                }
            } header: {
                Text(t("目标图片", "Target image"))
            } footer: {
                Text(t("优先显示 AppIcon；替换其他图片不会改变桌面图标。",
                       "AppIcon files are listed first; replacing other images does not change the home-screen icon."))
            }

            Section {
                Button {
                    apply()
                } label: {
                    HStack {
                        Label(t("应用并重新打包", "Apply and repack"), systemImage: "hammer")
                        Spacer()
                        if isWorking { ProgressView() }
                    }
                }
                .disabled(isWorking || themeImage == nil || inventory.isEmpty || sourceURL == nil)

                if analysis.hasAssetsCar != true, inventory.contains(where: { $0.fileName.hasPrefix("AppIcon") }) {
                    Button {
                        applyAllIcons()
                    } label: {
                        Label(t("替换全部 AppIcon 文件", "Replace all AppIcon files"), systemImage: "app.badge")
                    }
                    .disabled(isWorking || themeImage == nil || sourceURL == nil)
                }

                if let errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.danger)
                }
            }

            if let result {
                Section {
                    LabeledContent(t("替换数量", "Replaced"), value: "\(result.replacedPaths.count)")
                    LabeledContent(t("移除签名文件", "Signature removed"), value: "\(result.removedSignatureFiles.count)")
                    VStack(alignment: .leading, spacing: 3) {
                        Text("SHA-256")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                        Text(result.beforeSHA256).font(.caption2.monospaced()).lineLimit(1)
                        Text(result.afterSHA256).font(.caption2.monospaced()).lineLimit(1)
                    }
                    if let verification {
                        Label(verification, systemImage: "checkmark.seal")
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.success)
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
                    Text(t("处理成功只表示文件已生成并通过结构检查；安装前必须在爱思重签。",
                           "Success means the file was generated and structurally checked; it must be re-signed in 爱思 before install."))
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("应用主题", "Apply theme"))
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadInventory()
        }
    }

    private func loadInventory() async {
        guard let sourceURL else { return }
        do {
            let entries = try await container.ipaProcessingService.inventory(sourceURL: sourceURL)
            inventory = entries
            selectedPath = entries.first(where: { $0.fileName.hasPrefix("AppIcon") })?.path ?? entries.first?.path
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func apply() {
        guard let sourceURL,
              let themeImage,
              let imageData = themeImage.pngData() ?? themeImage.jpegData(compressionQuality: 0.95),
              let path = selectedPath ?? inventory.first?.path else { return }

        isWorking = true
        errorMessage = nil
        Task {
            defer { isWorking = false }
            do {
                let processed = try await container.ipaProcessingService.process(
                    sourceURL: sourceURL,
                    mutations: [IPAMutation(path: path, data: imageData)]
                )
                result = processed
                verification = try verifyOutput(processed, expectedBundle: analysis.bundleIdentifier)
                container.auditLog.record(
                    .themeProcessed,
                    subject: "\(scheme.name) · \(path)"
                )
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    private var themeImageData: Data? {
        guard let themeImage else { return nil }
        return themeImage.pngData() ?? themeImage.jpegData(compressionQuality: 0.95)
    }

    private func applyAllIcons() {
        guard let sourceURL, let imageData = themeImageData else { return }
        isWorking = true
        errorMessage = nil
        Task {
            defer { isWorking = false }
            do {
                let processed = try await container.ipaProcessingService.replaceLooseAppIcons(sourceURL: sourceURL, imageData: imageData)
                result = processed
                verification = try verifyOutput(processed, expectedBundle: analysis.bundleIdentifier)
                container.auditLog.record(.themeProcessed, subject: "\(scheme.name) · all AppIcon")
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func verifyOutput(_ processed: IPAProcessResult, expectedBundle: String?) throws -> String {
        let data = try Data(contentsOf: processed.outputURL)
        let archive = try ZipArchive(data: data)
        guard let infoEntry = archive.entries.first(where: { $0.path.hasSuffix(".app/Info.plist") }) else {
            throw IPAProcessError.invalidInfoPlist
        }
        let infoData = try archive.data(for: infoEntry)
        guard let plist = try PropertyListSerialization.propertyList(from: infoData, options: [], format: nil) as? [String: Any] else {
            throw IPAProcessError.invalidInfoPlist
        }
        let bundle = plist["CFBundleIdentifier"] as? String
        let version = plist["CFBundleShortVersionString"] as? String
        if let expectedBundle, bundle != expectedBundle {
            throw IPAProcessError.invalidInfoPlist
        }
        return t("输出结构校验通过：\(bundle ?? "—") · \(version ?? "—")；签名未验证",
                 "Output structure verified: \(bundle ?? "—") · \(version ?? "—"); signature not verified")
    }
}

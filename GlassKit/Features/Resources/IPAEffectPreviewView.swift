import SwiftUI
import UIKit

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

    private var bundleID: String {
        switch channel {
        case .qq: "com.tencent.mqq"
        case .douyin: "com.ss.iphone.ugc.Aweme"
        default: "com.tencent.xin"
        }
    }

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

import SwiftUI
import UIKit

/// Separate IPA record page. Import/analysis records come from AnalysisStore;
/// processed outputs come from the local Processed directory.
struct IPARecordsView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var processedFiles: [URL] {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let directory = base.appendingPathComponent("GlassKit", isDirectory: true).appendingPathComponent("Processed", isDirectory: true)
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.contentModificationDateKey])) ?? []
        return files.filter { $0.pathExtension.lowercased() == "ipa" }
            .sorted { lhs, rhs in
                let l = (try? lhs.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                let r = (try? rhs.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                return l > r
            }
    }

    var body: some View {
        List {
            Section {
                if container.analysisStore.analyses.isEmpty {
                    Text(t("还没有 IPA 导入记录。", "No IPA import records yet."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                } else {
                    ForEach(container.analysisStore.analyses) { analysis in
                        NavigationLink {
                            IPAProcessView(analysis: analysis)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(analysis.fileName).font(.subheadline)
                                Text(analysis.status.localizedTitle.value(for: language))
                                    .font(.caption)
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                            }
                        }
                    }
                }
            } header: {
                Text(t("IPA 导入与处理记录", "IPA imports and processing"))
            } footer: {
                Text(t("记录与主题制作记录分开保存；点击可继续处理。", "Kept separately from theme records; tap to continue processing."))
            }

            Section {
                if container.ipaProcessRecordStore.records.isEmpty {
                    Text(t("还没有 IPA 处理结果。", "No IPA processing results yet."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                } else {
                    ForEach(container.ipaProcessRecordStore.records) { record in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(record.outputFileName).font(.subheadline)
                            Text(t("已修改但未签名 · 替换 \(record.replacedPaths.count) 项", "Modified, unsigned · \(record.replacedPaths.count) replacements"))
                                .font(.caption)
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                    }
                }
            } header: {
                Text(t("最近处理结果", "Recent processing results"))
            } footer: {
                Text(t("处理记录与主题记录分开保存；未签名文件仍需外部重签。", "Processing records are stored separately from theme records; unsigned files still need external re-signing."))
            }

            Section {
                if processedFiles.isEmpty {
                    Text(t("还没有处理后的未签名 IPA。", "No processed unsigned IPA yet."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                } else {
                    ForEach(processedFiles, id: \.self) { url in
                        ShareLink(item: url) {
                            Label(url.lastPathComponent, systemImage: "doc.zipper")
                                .lineLimit(1)
                        }
                    }
                }
            } header: {
                Text(t("已处理文件", "Processed files"))
            } footer: {
                Text(t("这些文件是修改后的未签名 IPA；重新签名和安装由外部工具完成。", "These are modified unsigned IPAs; re-signing and installation are done by external tools."))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("IPA 处理记录", "IPA processing records"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

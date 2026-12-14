import SwiftUI
import UniformTypeIdentifiers
import UIKit

/// A native file card for the most recent IPA analysis. The import is real:
/// the chosen file is copied into the sandbox and parsed by IPAAnalysisService.
/// Nothing here modifies or signs the app.
struct IPACard: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    var channel: SocialChannel? = nil

    @State private var showImporter = false
    @State private var isAnalyzing = false
    @State private var errorMessage: String?
    @State private var pendingDeletion: IPAAnalysis?

    init(channel: SocialChannel? = nil) {
        self.channel = channel
    }

    private var language: AppLanguage { settings.language }

    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var latest: IPAAnalysis? {
        guard let channel, !channel.bundlePrefixes.isEmpty else {
            return container.analysisStore.latest
        }
        return container.analysisStore.analyses.first { analysis in
            guard let bundle = analysis.bundleIdentifier?.lowercased() else { return false }
            return channel.bundlePrefixes.contains { bundle.hasPrefix($0.lowercased()) }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let analysis = latest {
                filled(analysis)
            } else {
                empty
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(GlassTheme.Palette.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(GlassTheme.Palette.stroke.opacity(0.7), lineWidth: 0.5)
        )
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [UTType(filenameExtension: "ipa") ?? .data],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                analyze(url)
            case .failure(let error):
                errorMessage = error.localizedDescription
            }
        }
        .alert(t("IPA 导入失败", "IPA import failed"), isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button(t("好", "OK"), role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? t("文件无法读取。", "The file could not be read."))
        }
        .confirmationDialog(
            t("删除这份分析记录？", "Delete this analysis?"),
            isPresented: Binding(
                get: { pendingDeletion != nil },
                set: { if !$0 { pendingDeletion = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button(t("删除", "Delete"), role: .destructive) {
                if let analysis = pendingDeletion {
                    container.ipaAnalysisService.removeStoredFile(for: analysis)
                    container.analysisStore.delete(id: analysis.id)
                }
                pendingDeletion = nil
            }
            Button(t("取消", "Cancel"), role: .cancel) { pendingDeletion = nil }
        } message: {
            Text(t("只会删除本应用内的副本，不影响原始文件。", "Only this app's copy is removed; the original file is untouched."))
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 14) {
                Image(systemName: "doc.zipper")
                    .font(.system(size: 34, weight: .regular))
                    .foregroundStyle(GlassTheme.Palette.accent)
                    .frame(width: 52, height: 52)
                    .background(GlassTheme.Palette.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(t("导入 IPA 文件", "Import an IPA"))
                        .font(.headline)
                    Text(t("支持 .ipa，仅在本机分析，不上传。", "Supports .ipa. Analysed on device, never uploaded."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
                Spacer(minLength: 0)
            }

            Button {
                showImporter = true
            } label: {
                HStack {
                    Label(t("选择 IPA 文件", "Choose IPA"), systemImage: "folder.badge.plus")
                    Spacer()
                    if isAnalyzing { ProgressView() }
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isAnalyzing)
        }
    }

    private func filled(_ analysis: IPAAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "doc.zipper")
                    .font(.system(size: 26))
                    .foregroundStyle(GlassTheme.Palette.accent)
                    .frame(width: 44, height: 44)
                    .background(GlassTheme.Palette.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(analysis.fileName)
                        .font(.headline)
                        .lineLimit(1)
                    Text(detailLine(analysis))
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                        .lineLimit(2)
                    Text(identityLine(analysis))
                        .font(.caption2)
                        .foregroundStyle(GlassTheme.Palette.textTertiary)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                StatusPill(
                    text: analysis.status.localizedTitle.value(for: language),
                    tone: analysis.status.pillTone
                )
            }

            HStack(spacing: 10) {
                NavigationLink {
                    IPAAnalysisDetailView(analysis: analysis)
                } label: {
                    Text(t("查看分析", "View analysis"))
                }
                .buttonStyle(.bordered)

                NavigationLink {
                    IPAProcessView(analysis: analysis)
                } label: {
                    Text(t("处理", "Process"))
                }
                .buttonStyle(.bordered)

                Button(t("更换", "Replace")) { showImporter = true }
                    .buttonStyle(.bordered)
                    .disabled(isAnalyzing)

                Spacer()

                Menu {
                    if let url = container.ipaAnalysisService.storedFileURL(for: analysis) {
                        ShareLink(item: url) {
                            Label(t("导出原始 IPA", "Export original IPA"), systemImage: "square.and.arrow.up")
                        }
                    }
                    Button(t("删除记录", "Delete record"), role: .destructive) {
                        pendingDeletion = analysis
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                }
                .accessibilityLabel(t("更多操作", "More"))
            }

            NavigationLink {
                InstallGuideView()
            } label: {
                Label(t("如何安装 IPA", "How to install"), systemImage: "questionmark.circle")
                    .font(.caption)
            }
        }
    }

    private func detailLine(_ analysis: IPAAnalysis) -> String {
        let size = ByteCountFormatter.string(fromByteCount: analysis.fileSize, countStyle: .file)
        var parts = [size]
        if let version = analysis.version {
            parts.append("v\(version)" + (analysis.buildNumber.map { " (\($0))" } ?? ""))
        }
        return parts.joined(separator: " · ")
    }

    private func identityLine(_ analysis: IPAAnalysis) -> String {
        let bundle = analysis.bundleIdentifier ?? t("未知 Bundle ID", "Unknown bundle ID")
        let arch = analysis.architectures.joined(separator: ", ")
        return arch.isEmpty ? bundle : "\(bundle) · \(arch)"
    }

    private func analyze(_ url: URL) {
        isAnalyzing = true
        Task {
            defer { isAnalyzing = false }
            do {
                let analysis = try await container.ipaAnalysisService.analyze(
                    fileURL: url,
                    systemVersion: UIDevice.current.systemVersion
                )
                container.analysisStore.add(analysis)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

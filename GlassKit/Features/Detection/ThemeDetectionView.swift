import SwiftUI
import UIKit

/// Shared detection screen for every theme. Items are produced by
/// ThemeDetectionEngine from the user's real IPA, certificates and plugins.
struct ThemeDetectionView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    let scheme: BeautyScheme
    let themeTitle: String

    @State private var report: DetectionReport?
    @State private var signingPath: ThemeSigningPath = .aiSi
    @State private var isDetecting = false

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var matchingAnalysis: IPAAnalysis? {
        if scheme.channel == .custom {
            return container.analysisStore.latest
        }
        return container.analysisStore.analyses.first { analysis in
            guard let bundle = analysis.bundleIdentifier?.lowercased() else { return false }
            return scheme.channel.bundlePrefixes.contains { bundle.hasPrefix($0.lowercased()) }
        }
    }

    var body: some View {
        List {
            Section {
                Picker(t("签名方式", "Signing method"), selection: $signingPath) {
                    ForEach(ThemeSigningPath.allCases) { path in
                        Text(path.title.value(for: language)).tag(path)
                    }
                }
                .pickerStyle(.segmented)
            } footer: {
                Text(t("选择爱思签名后，不再提示导入证书和描述文件；由爱思用你的 Apple ID 完成重签。",
                       "With 爱思 selected, certificate and profile imports are not requested; 爱思 re-signs with your Apple ID."))
            }

            if let report {
                summarySection(report)
                checksSection(report)
                if !report.missing.isEmpty {
                    Section {
                        ForEach(report.missing, id: \.self) { item in
                            Text("• \(item)")
                                .font(.caption)
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                    } header: {
                        Text(t("缺失项目", "Missing items"))
                    }
                }
                actionSection(report)
            } else if isDetecting {
                Section {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text(t("正在检测…", "Checking…"))
                    }
                }
            } else {
                Section {
                    Text(t("尚未检测。", "Not checked yet."))
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("应用检测", "Environment check"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    runDetection()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .disabled(isDetecting)
                .accessibilityLabel(t("重新检测", "Check again"))
            }
        }
        .task {
            if report == nil { runDetection() }
        }
        .onChange(of: signingPath) { _, _ in
            runDetection()
        }
    }

    private func summarySection(_ report: DetectionReport) -> some View {
        Section {
            LabeledContent(t("主题", "Theme"), value: report.themeName)
            LabeledContent(t("目标 App", "Target"), value: report.target.displayName.value(for: language))
            LabeledContent(t("IPA", "IPA"), value: report.ipaFileName ?? t("未导入", "Not imported"))
            LabeledContent(t("IPA 版本", "IPA version"), value: report.ipaVersion ?? "—")
            LabeledContent(t("iOS 版本", "iOS"), value: report.iosVersion)
            LabeledContent(t("适配规则", "Rule"), value: "\(report.ruleID) · \(report.ruleVersion)")
            Text(report.capability)
                .font(.footnote)
                .foregroundStyle(report.canProcess ? GlassTheme.Palette.success : GlassTheme.Palette.warning)
        } header: {
            Text(t("检测摘要", "Summary"))
        } footer: {
            Text(t("检测通过只代表当前条件下可以开始处理，处理完成后仍需验证。",
                   "Passing means processing can start under the current conditions; the result still needs verification."))
        }
    }

    private func checksSection(_ report: DetectionReport) -> some View {
        Section {
            ForEach(report.items) { item in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(item.title)
                            .font(.subheadline.weight(.medium))
                        Spacer(minLength: 4)
                        StatusPill(text: item.status.title(language), tone: item.status.pillTone)
                    }
                    Text(item.result)
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textPrimary)
                    Text(item.reason)
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(t("需要：", "Requires: ") + item.requirement)
                        .font(.caption2)
                        .foregroundStyle(GlassTheme.Palette.textTertiary)
                    if let solution = item.solution {
                        Label(solution, systemImage: "wrench.and.screwdriver")
                            .font(.caption2)
                            .foregroundStyle(GlassTheme.Palette.accent)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let alternative = item.alternative {
                        Label(alternative, systemImage: "arrow.triangle.branch")
                            .font(.caption2)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.vertical, 2)
            }
        } header: {
            Text(t("检测项目", "Checks"))
        }
    }

    @ViewBuilder
    private func actionSection(_ report: DetectionReport) -> some View {
        Section {
            if report.canProcess, let analysis = matchingAnalysis {
                NavigationLink {
                    ThemeApplyView(scheme: scheme, analysis: analysis, report: report)
                } label: {
                    Label(t("进入处理流程", "Start processing"), systemImage: "hammer")
                }
            } else {
                Text(t("检测未通过，不能开始处理。你仍然可以预览、编辑和导出主题。",
                       "Detection did not pass, so processing cannot start. You can still preview, edit and export the theme."))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.warning)
            }

            if matchingAnalysis == nil {
                IPACard(channel: scheme.channel)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }

            NavigationLink {
                CertificatesView()
            } label: {
                Label(t("管理证书与描述文件", "Manage certificates"), systemImage: "checkmark.seal")
            }
            NavigationLink {
                PermissionGuideView()
            } label: {
                Label(t("证书与权限说明", "Certificates & permissions"), systemImage: "questionmark.circle")
            }
        } header: {
            Text(t("下一步", "Next step"))
        }
    }

    private func runDetection() {
        guard !isDetecting else { return }
        isDetecting = true
        let analysis = matchingAnalysis
        let assets = Set(container.assetLibrary.assets.map(\.id))
        let plugins = container.pluginLibrary.records.map(\.manifest)
        let certificates = container.certificateVault.records
        let ios = UIDevice.current.systemVersion

        let result = container.themeDetectionEngine.detect(
            scheme: scheme,
            analysis: analysis,
            certificates: certificates,
            plugins: plugins,
            existingAssetIDs: assets,
            currentIOS: ios,
            language: language,
            signingPath: signingPath
        )
        report = result
        container.detectionStore.add(result)
        container.auditLog.record(
            .themeDetected,
            subject: "\(themeTitle) · \(scheme.channel.displayName.value(for: language)) · \(result.canProcess ? t("可处理", "Processable") : t("未通过", "Blocked"))"
        )
        isDetecting = false
    }
}

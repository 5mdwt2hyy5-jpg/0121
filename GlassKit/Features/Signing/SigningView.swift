import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct SigningView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    @State private var summary: SigningEnvironmentSummary = .unsigned
    @State private var showImporter = false
    @State private var isAnalyzing = false
    @State private var importError: String?

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }

    var embedsInNavigationStack = true

    init(embedsInNavigationStack: Bool = true) {
        self.embedsInNavigationStack = embedsInNavigationStack
    }

    var body: some View {
        if embedsInNavigationStack {
            NavigationStack { content }
        } else {
            content
        }
    }

    private var content: some View {
        List {
            Section {
                RiskNoticeBanner(text: l10n.t(.riskBanner))
            }
            environmentSection
            ipaSection
            modesSection
            diagnosticsSection
            remoteSigningSection
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(l10n.t(.signingTitle))
        .onAppear { summary = container.signingInspector.inspect() }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.data],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                analyze(url)
            case .failure(let error):
                importError = error.localizedDescription
            }
        }
        .alert(
            l10n.t(.signingAnalysisFailedTitle),
            isPresented: Binding(
                get: { importError != nil },
                set: { if !$0 { importError = nil } }
            )
        ) {
            Button(l10n.t(.commonDone), role: .cancel) {
                importError = nil
            }
        } message: {
            Text(importError ?? l10n.t(.errorInvalidIPA))
        }
    }

    private var ipaSection: some View {
        Section {
            Button {
                showImporter = true
            } label: {
                HStack {
                    Label(l10n.t(.signingImportIPA), systemImage: "doc.badge.plus")
                    Spacer()
                    if isAnalyzing {
                        ProgressView()
                    }
                }
            }
            .disabled(isAnalyzing)

            if container.analysisStore.analyses.isEmpty {
                EmptyStateView(
                    systemImage: "doc.text.magnifyingglass",
                    title: l10n.t(.signingNoAnalyses),
                    message: l10n.t(.signingNoAnalysesMessage)
                )
            } else {
                ForEach(container.analysisStore.analyses) { analysis in
                    NavigationLink {
                        IPAAnalysisDetailView(analysis: analysis)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(alignment: .firstTextBaseline, spacing: GlassTheme.Spacing.sm) {
                                Text(analysis.fileName)
                                    .font(.subheadline)
                                    .lineLimit(1)
                                Spacer(minLength: 0)
                                StatusPill(
                                    text: analysis.status.localizedTitle.value(for: language),
                                    tone: analysis.status.pillTone
                                )
                            }
                            Text(summaryLine(for: analysis))
                                .font(.caption)
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                                .lineLimit(1)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        } header: {
            Text(l10n.t(.signingIPASection))
        } footer: {
            Text(l10n.t(.signingImportRiskNote))
        }
    }

    private func summaryLine(for analysis: IPAAnalysis) -> String {
        var parts: [String] = []
        if let bundle = analysis.bundleIdentifier { parts.append(bundle) }
        parts.append(analysis.analyzedAt.formatted(date: .abbreviated, time: .shortened))
        parts.append("\(analysis.failedCount)/\(analysis.checks.count)")
        return parts.joined(separator: " · ")
    }

    private func analyze(_ url: URL) {
        guard !isAnalyzing else { return }
        isAnalyzing = true

        Task {
            defer { isAnalyzing = false }
            let previous = container.analysisStore.analyses
            do {
                let report = try await container.ipaAnalysisService.analyze(
                    fileURL: url,
                    systemVersion: UIDevice.current.systemVersion
                )
                container.analysisStore.add(report)
                container.auditLog.record(.ipaAnalyzed, subject: report.fileName)

                let kept = Set(container.analysisStore.analyses.map(\.id))
                for old in previous where !kept.contains(old.id) {
                    container.ipaAnalysisService.removeStoredFile(for: old)
                }
                importError = nil
            } catch is IPAInspectionError {
                importError = l10n.t(.errorInvalidIPA)
            } catch let error as AppError {
                importError = error.localizedDescription
            } catch {
                importError = l10n.t(.errorInvalidIPA)
            }
        }
    }

    private var environmentSection: some View {
        Section {
            HStack(alignment: .firstTextBaseline) {
                Text(l10n.t(.signingDetectedKind))
                    .font(.subheadline)
                Spacer(minLength: GlassTheme.Spacing.sm)
                StatusPill(
                    text: summary.kind.title.value(for: language),
                    tone: summary.kind.pillTone
                )
            }

            if let profileName = summary.profileName {
                InfoRow(label: l10n.t(.signingEnvironmentProfile), value: profileName)
            }
            if let team = summary.teamIdentifier {
                InfoRow(label: l10n.t(.signingEnvironmentTeam), value: team, monospaced: true)
            }
            if let expiration = summary.expirationDate {
                InfoRow(
                    label: l10n.t(.signingEnvironmentExpiry),
                    value: expiration.formatted(date: .abbreviated, time: .omitted)
                )
            }
            if let devices = summary.provisionedDeviceCount {
                InfoRow(label: l10n.t(.signingEnvironmentDevices), value: "\(devices)")
            }

            Text(summary.kind.explanation.value(for: language))
                .font(.footnote)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
        } header: {
            Text(l10n.t(.signingEnvironmentSection))
        } footer: {
            Text(l10n.t(.signingEnvironmentNote))
        }
    }

    private var modesSection: some View {
        Section {
            ForEach(SigningModeCatalog.modes) { mode in
                NavigationLink {
                    SigningModeDetailView(mode: mode)
                } label: {
                    HStack(alignment: .firstTextBaseline) {
                        Text(mode.title.value(for: language))
                            .font(.subheadline)
                        Spacer(minLength: GlassTheme.Spacing.sm)
                        StatusPill(
                            text: mode.canInstallOnDevice
                                ? l10n.t(.commonYes)
                                : l10n.t(.commonNo),
                            tone: mode.canInstallOnDevice ? .success : .neutral
                        )
                    }
                }
            }
        } header: {
            Text(l10n.t(.signingKindsSection))
        } footer: {
            Text(l10n.t(.signingKindsFootnote))
        }
    }

    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var remoteSigningSection: some View {
        Section {
            HStack {
                Label(t("GitHub 签名工作流", "GitHub signing workflow"), systemImage: "cloud")
                Spacer()
                StatusPill(text: t("需要配置", "Needs setup"), tone: .info)
            }
            Text(t("需要你自己的 .p12、.mobileprovision、Team ID 与 GitHub Secrets；工作流不接收 Apple ID 密码，也不会伪造签名。",
                   "Requires your own .p12, .mobileprovision, Team ID and GitHub secrets; the workflow never takes an Apple ID password or fakes a signature."))
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
        } header: {
            Text(t("远程签名服务", "Remote signing"))
        } footer: {
            Text(t("配置方法见 docs/SIGNING.md。没有 p12 时继续使用爱思签名。",
                   "See docs/SIGNING.md. Keep using 爱思 when you have no p12."))
        }
    }
    private var diagnosticsSection: some View {
        Section {
            Text(l10n.t(.signingDiagnosticsNote))
                .font(.footnote)
            VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                Text(l10n.t(.signingPlannedChecks))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                Text(l10n.t(.signingDiagnosticsPlanned))
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }
        } header: {
            Text(l10n.t(.signingDiagnosticsSection))
        }
    }
}

struct SigningModeDetailView: View {
    @Environment(AppSettings.self) private var settings
    let mode: SigningMode

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }

    var body: some View {
        List {
            Section {
                Text(mode.summary.value(for: language))
            }

            Section {
                ForEach(mode.requirements.indices, id: \.self) { index in
                    Label(mode.requirements[index].value(for: language), systemImage: "checkmark.circle")
                        .font(.subheadline)
                }
            } header: {
                Text(l10n.t(.commonRequired))
            }

            Section {
                ForEach(mode.limitations.indices, id: \.self) { index in
                    Label(mode.limitations[index].value(for: language), systemImage: "exclamationmark.triangle")
                        .font(.subheadline)
                }
            } header: {
                Text(l10n.t(.riskTitle))
            }

            Section {
                HStack {
                    Text(l10n.t(.signingCanInstall))
                    Spacer()
                    StatusPill(
                        text: mode.canInstallOnDevice ? l10n.t(.commonYes) : l10n.t(.commonNo),
                        tone: mode.canInstallOnDevice ? .success : .danger
                    )
                }
            } header: {
                Text(l10n.t(.signingCanInstall))
            }

            Section {
                HStack {
                    Text(l10n.t(.signingCanDistribute))
                    Spacer()
                    StatusPill(
                        text: mode.canDistributeThroughStore ? l10n.t(.commonYes) : l10n.t(.commonNo),
                        tone: mode.canDistributeThroughStore ? .success : .danger
                    )
                }
            } header: {
                Text(l10n.t(.signingCanDistribute))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(mode.title.value(for: language))
        .navigationBarTitleDisplayMode(.inline)
    }
}

import SwiftUI

struct IPAAnalysisDetailView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    let analysis: IPAAnalysis

    @State private var showDeleteConfirmation = false

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }

    var body: some View {
        List {
            summarySection
            checksSection
            artifactsSection
            profileSection
            deleteSection
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(l10n.t(.signingIPASection))
        .navigationBarTitleDisplayMode(.inline)
        .alert(
            l10n.t(.signingDeleteAnalysis),
            isPresented: $showDeleteConfirmation
        ) {
            Button(l10n.t(.commonDelete), role: .destructive) {
                delete()
            }
            Button(l10n.t(.commonCancel), role: .cancel) {}
        } message: {
            Text(l10n.t(.signingDeleteAnalysisMessage))
        }
    }

    // MARK: - Summary

    private var summarySection: some View {
        Section {
            HStack {
                Text(l10n.t(.signingStatusTitle))
                    .font(.subheadline)
                Spacer()
                StatusPill(
                    text: analysis.status.localizedTitle.value(for: language),
                    tone: analysis.status.pillTone
                )
            }

            InfoRow(label: l10n.t(.signingFile), value: analysis.fileName)
            InfoRow(label: l10n.t(.signingSize), value: ByteCountFormatter.string(fromByteCount: analysis.fileSize, countStyle: .file))
            InfoRow(label: l10n.t(.pluginsSupportedIOS), value: analysis.minimumOS ?? "—")
            if let bundle = analysis.bundleIdentifier {
                InfoRow(label: "Bundle ID", value: bundle, monospaced: true)
            }
            if let version = analysis.version {
                InfoRow(label: l10n.t(.pluginsVersion), value: "\(version) (\(analysis.buildNumber ?? "—"))")
            }
            InfoRow(
                label: l10n.t(.homeDeviceIdentifier),
                value: analysis.architectures.isEmpty ? "—" : analysis.architectures.joined(separator: ", "),
                monospaced: true
            )

            Text(analysis.sha256)
                .font(.system(.caption2, design: .monospaced))
                .textSelection(.enabled)
                .foregroundStyle(GlassTheme.Palette.textSecondary)

            HStack {
                Text(l10n.t(.signingRetainedFile))
                    .font(.subheadline)
                Spacer()
                StatusPill(
                    text: container.ipaAnalysisService.storedFileURL(for: analysis) == nil
                        ? l10n.t(.signingRetainedNo)
                        : l10n.t(.signingRetainedYes),
                    tone: container.ipaAnalysisService.storedFileURL(for: analysis) == nil ? .neutral : .success
                )
            }
        } header: {
            Text(l10n.t(.signingAnalysisSummary))
        } footer: {
            Text(analysis.analyzedAt.formatted(date: .abbreviated, time: .shortened))
        }
    }

    // MARK: - Checks

    private var checksSection: some View {
        Section {
            ForEach(analysis.checks) { check in
                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                    HStack(alignment: .firstTextBaseline, spacing: GlassTheme.Spacing.xs) {
                        Text(check.title.value(for: language))
                            .font(.subheadline.weight(.medium))
                        Spacer(minLength: GlassTheme.Spacing.xs)
                        StatusPill(
                            text: check.status.localizedTitle.value(for: language),
                            tone: check.status.pillTone
                        )
                    }

                    Text(check.finding.value(for: language))
                        .font(.footnote)

                    detailRow(l10n.t(.signingMissing), check.missing)
                    detailRow(l10n.t(.signingReason), check.reason)
                    detailRow(l10n.t(.signingSolution), check.solution)

                    if let risk = check.risk {
                        HStack(spacing: GlassTheme.Spacing.xs) {
                            Text(l10n.t(.signingRisk))
                                .font(.caption2)
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                            StatusPill(
                                text: risk.localizedTitle.value(for: language),
                                tone: risk.pillTone
                            )
                        }
                    }
                }
                .padding(.vertical, 6)
            }
        } header: {
            Text(l10n.t(.signingChecks))
        } footer: {
            Text(l10n.t(.signingDiagnosticsNote))
        }
    }

    @ViewBuilder
    private func detailRow(_ label: String, _ value: LocalizedText?) -> some View {
        if let value {
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.caption2)
                    .foregroundStyle(GlassTheme.Palette.textTertiary)
                Text(value.value(for: language))
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }
        }
    }

    // MARK: - Artifacts

    @ViewBuilder
    private var artifactsSection: some View {
        if !analysis.dylibs.isEmpty || !analysis.frameworks.isEmpty {
            Section {
                if !analysis.dylibs.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(l10n.t(.signingDylibs))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                        ForEach(analysis.dylibs.prefix(40), id: \.self) { dylib in
                            Text(dylib)
                                .font(.system(.caption2, design: .monospaced))
                        }
                    }
                }

                if !analysis.frameworks.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(l10n.t(.signingFrameworks))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                        ForEach(analysis.frameworks.prefix(30), id: \.self) { framework in
                            Text(framework)
                                .font(.system(.caption2, design: .monospaced))
                        }
                    }
                }
            } header: {
                Text(l10n.t(.signingDylibs))
            }
        }
    }

    // MARK: - Profile

    @ViewBuilder
    private var profileSection: some View {
        if let profile = analysis.profile {
            Section {
                if let name = profile.name {
                    InfoRow(label: l10n.t(.signingProfile), value: name)
                }
                if let team = profile.teamIdentifier {
                    InfoRow(label: l10n.t(.signingEnvironmentTeam), value: team, monospaced: true)
                }
                if let appID = profile.applicationIdentifier {
                    InfoRow(label: "application-identifier", value: appID, monospaced: true)
                }
                if let expiration = profile.expirationDate {
                    InfoRow(
                        label: l10n.t(.signingEnvironmentExpiry),
                        value: expiration.formatted(date: .abbreviated, time: .omitted)
                    )
                }
                if let devices = profile.provisionedDeviceCount {
                    InfoRow(label: l10n.t(.signingEnvironmentDevices), value: "\(devices)")
                }
                InfoRow(label: "get-task-allow", value: profile.getTaskAllow ? "true" : "false")
                if !profile.appGroups.isEmpty {
                    InfoRow(label: "App Groups", value: profile.appGroups.joined(separator: ", "))
                }
                if !profile.keychainGroups.isEmpty {
                    InfoRow(label: "Keychain Groups", value: profile.keychainGroups.joined(separator: ", "))
                }

                if !analysis.certificates.isEmpty {
                    ForEach(analysis.certificates) { certificate in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(certificate.subject)
                                .font(.caption)
                            Text(certificateValidity(certificate))
                                .font(.system(.caption2, design: .monospaced))
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                    }
                }
            } header: {
                Text(l10n.t(.signingProfile))
            }
        }
    }

    private func certificateValidity(_ certificate: CertificateSummary) -> String {
        let before = certificate.notBefore?.formatted(date: .abbreviated, time: .omitted) ?? "?"
        let after = certificate.notAfter?.formatted(date: .abbreviated, time: .omitted) ?? "?"
        return "\(before) → \(after)"
    }

    // MARK: - Delete

    private var deleteSection: some View {
        Section {
            Button(l10n.t(.signingDeleteAnalysis), role: .destructive) {
                showDeleteConfirmation = true
            }
        } footer: {
            Text(l10n.t(.signingDeleteAnalysisMessage))
        }
    }

    private func delete() {
        container.ipaAnalysisService.removeStoredFile(for: analysis)
        container.analysisStore.delete(id: analysis.id)
        dismiss()
    }
}

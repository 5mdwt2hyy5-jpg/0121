import SwiftUI

struct SigningView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    @State private var summary: SigningEnvironmentSummary = .unsigned

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }

    var body: some View {
        NavigationStack {
            List {
                environmentSection
                modesSection
                diagnosticsSection
            }
            .scrollContentBackground(.hidden)
            .background(ScreenBackground())
            .navigationTitle(l10n.t(.signingTitle))
            .onAppear { summary = container.signingInspector.inspect() }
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

    private var diagnosticsSection: some View {
        Section {
            PlannedFeatureNote(
                title: l10n.t(.signingDiagnosticsSection),
                detail: l10n.t(.signingDiagnosticsNote),
                stage: l10n.t(.stageThree)
            )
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

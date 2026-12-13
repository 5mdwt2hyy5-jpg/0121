import SwiftUI

struct AdaptationView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    let scheme: BeautyScheme

    @State private var report: AdaptationReport?
    @State private var exportURL: URL?
    @State private var showRiskConfirmation = false
    @State private var showVerificationSheet = false
    @State private var exportError: String?

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }
    private var adapter: any TargetAdapter { TargetAdapters.adapter(for: scheme.channel) }

    var body: some View {
        List {
            environmentSection
            capabilitiesSection
            requirementsSection
            ipaSection
            exportSection
            verificationSection
            riskSection
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(l10n.t(.adaptationTitle))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: rebuild)
        .sheet(isPresented: $showVerificationSheet) {
            NavigationStack {
                VerificationFormView(scheme: scheme) { note, outcomes in
                    saveVerification(note: note, outcomes: outcomes)
                }
                .environment(container)
                .environment(container.settings)
            }
        }
        .confirmationDialog(
            l10n.t(.adaptationRiskConfirmTitle),
            isPresented: $showRiskConfirmation,
            titleVisibility: .visible
        ) {
            Button(l10n.t(.adaptationExport), role: .destructive) {
                exportPlan()
            }
            Button(l10n.t(.commonCancel), role: .cancel) {}
        } message: {
            Text(l10n.t(.adaptationRiskConfirmMessage))
        }
    }

    // MARK: - Environment

    @ViewBuilder
    private var environmentSection: some View {
        if let report {
            Section {
                InfoRow(label: l10n.t(.adaptationScheme), value: scheme.trimmedName.isEmpty ? scheme.channel.displayName.value(for: language) : scheme.trimmedName)
                InfoRow(label: l10n.t(.homeDeviceModel), value: "\(report.environment.deviceModel) · iOS \(report.environment.systemVersion)")
                InfoRow(
                    label: l10n.t(.adaptationSigning),
                    value: SigningProfileKind(rawValue: report.environment.signingKind)?.title.value(for: language) ?? report.environment.signingKind
                )

                HStack {
                    Text(l10n.t(.adaptationInjection))
                        .font(.subheadline)
                    Spacer()
                    StatusPill(
                        text: report.environment.allowsInjection
                            ? l10n.t(.adaptationInjectionPossible)
                            : l10n.t(.adaptationInjectionBlocked),
                        tone: report.environment.allowsInjection ? .warning : .success
                    )
                }

                if !report.environment.jailbreakIndicators.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(l10n.t(.adaptationIndicators))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                        Text(report.environment.jailbreakIndicators.joined(separator: "\n"))
                            .font(.system(.caption2, design: .monospaced))
                    }
                }

                if !report.environment.injectedLibraries.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("DYLD_INSERT_LIBRARIES")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                        Text(report.environment.injectedLibraries.joined(separator: "\n"))
                            .font(.system(.caption2, design: .monospaced))
                    }
                }

                Text(report.environment.note.value(for: language))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } header: {
                Text(l10n.t(.adaptationEnvironment))
            }
        }
    }

    // MARK: - Capabilities

    private var capabilitiesSection: some View {
        Section {
            if let report {
                ForEach(report.areas) { area in
                    VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                        HStack(alignment: .firstTextBaseline, spacing: GlassTheme.Spacing.xs) {
                            Text(area.title.value(for: language))
                                .font(.subheadline.weight(.medium))
                            Spacer(minLength: GlassTheme.Spacing.xs)
                            StatusPill(
                                text: area.status.localizedTitle.value(for: language),
                                tone: area.status.pillTone
                            )
                        }

                        Text("\(l10n.t(.adaptationRequiredCapability)): \(area.requiredCapability)")
                            .font(.system(.caption2, design: .monospaced))
                            .foregroundStyle(GlassTheme.Palette.textSecondary)

                        ForEach(area.candidates) { candidate in
                            HStack(alignment: .firstTextBaseline, spacing: GlassTheme.Spacing.xs) {
                                Text("\(candidate.name) \(candidate.version)")
                                    .font(.caption)
                                StatusPill(
                                    text: candidate.compatible
                                        ? CompatibilityStatus.compatible.localizedTitle.value(for: language)
                                        : CompatibilityStatus.unsupported.localizedTitle.value(for: language),
                                    tone: candidate.compatible ? .success : .danger
                                )
                                Spacer(minLength: 0)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Text(report.notes.value(for: language))
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }
        } header: {
            Text(l10n.t(.adaptationCapabilities))
        }
    }

    // MARK: - Export

    private var requirementsSection: some View {
        Section {
            ForEach(adapter.supportedList) { capability in
                let requirement = adapter.requirement(for: capability)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: GlassTheme.Spacing.xs) {
                        Text(capability.localizedTitle.value(for: language))
                            .font(.subheadline)
                        Spacer(minLength: GlassTheme.Spacing.xs)
                        StatusPill(
                            text: requirement.level.localizedTitle.value(for: language),
                            tone: requirement.level.pillTone
                        )
                    }
                    Text(requirement.detail.value(for: language))
                        .font(.caption2)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                    if let pluginCapability = requirement.pluginCapability {
                        Text("capability: \(pluginCapability)")
                            .font(.system(.caption2, design: .monospaced))
                            .foregroundStyle(GlassTheme.Palette.textTertiary)
                    }
                }
                .padding(.vertical, 2)
            }
        } header: {
            Text(l10n.t(.beautyRequirements))
        } footer: {
            Text(adapter.notes.first?.value(for: language) ?? "")
        }
    }

    private var matchingAnalyses: [IPAAnalysis] {
        container.analysisStore.analyses.filter { analysis in
            guard let bundle = analysis.bundleIdentifier?.lowercased() else { return false }
            return scheme.channel.bundlePrefixes.contains { bundle.hasPrefix($0.lowercased()) }
        }
    }

    private var ipaSection: some View {
        Section {
            if matchingAnalyses.isEmpty {
                Text(l10n.t(.adaptationNoMatchingIPA))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } else {
                ForEach(matchingAnalyses) { analysis in
                    NavigationLink {
                        IPAAnalysisDetailView(analysis: analysis)
                    } label: {
                        HStack(alignment: .firstTextBaseline) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(analysis.fileName)
                                    .font(.subheadline)
                                    .lineLimit(1)
                                Text(analysis.version ?? "—")
                                    .font(.caption)
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                            }
                            Spacer()
                            StatusPill(
                                text: analysis.status.localizedTitle.value(for: language),
                                tone: analysis.status.pillTone
                            )
                        }
                    }
                }
            }
        } header: {
            Text(l10n.t(.adaptationIPA))
        } footer: {
            Text(l10n.t(.adaptationIPANote))
        }
    }

    private var exportSection: some View {
        Section {
            Button {
                showRiskConfirmation = true
            } label: {
                Label(l10n.t(.adaptationExport), systemImage: "square.and.arrow.up")
            }

            if let exportURL {
                ShareLink(item: exportURL) {
                    Label(l10n.t(.adaptationExportReady), systemImage: "doc.text")
                        .font(.caption)
                }
            }

            if let exportError {
                Text(exportError)
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.danger)
            }
        } footer: {
            Text(l10n.t(.adaptationRiskConfirmMessage))
        }
    }

    // MARK: - Verification

    private var verificationSection: some View {
        Section {
            Text(l10n.t(.adaptationManualDisclaimer))
                .font(.footnote)
                .foregroundStyle(GlassTheme.Palette.textSecondary)

            Button {
                showVerificationSheet = true
            } label: {
                Label(l10n.t(.adaptationRecord), systemImage: "checklist")
            }

            let records = container.verificationStore.verifications(for: scheme.id)
            if records.isEmpty {
                Text(l10n.t(.adaptationNoVerifications))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } else {
                ForEach(records.prefix(5)) { verification in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verification.recordedAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption.weight(.semibold))
                        Text(summary(for: verification))
                            .font(.caption2)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                        if !verification.note.isEmpty {
                            Text(verification.note)
                                .font(.caption2)
                        }
                    }
                }
            }
        } header: {
            Text(l10n.t(.adaptationVerification))
        }
    }

    // MARK: - Risks

    private var riskSection: some View {
        Section {
            ForEach(riskItems) { risk in
                NavigationLink {
                    RiskDetailView(item: risk)
                } label: {
                    HStack(alignment: .firstTextBaseline) {
                        Text(risk.title.value(for: language))
                            .font(.subheadline)
                        Spacer()
                        StatusPill(
                            text: risk.level.localizedTitle.value(for: language),
                            tone: risk.level.pillTone
                        )
                    }
                }
            }
        } header: {
            Text(l10n.t(.riskTitle))
        }
    }

    private var riskItems: [RiskItem] {
        (report?.riskIDs ?? ["client-binary", "unknown-dylib"]).compactMap { RiskCatalog.item(id: $0) }
    }

    // MARK: - Actions

    private func rebuild() {
        let device = container.deviceInfoProvider.current()
        let signing = container.signingInspector.inspect()
        let environment = container.environmentProbe.assess(signing: signing, device: device)

        report = container.adaptationEngine.build(
            scheme: scheme,
            plugins: container.pluginLibrary.records,
            environment: environment,
            systemVersion: device.systemVersion
        )
    }

    private func exportPlan() {
        guard let report else { return }

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        let data: Data
        do {
            data = try encoder.encode(report)
        } catch {
            exportError = error.localizedDescription
            return
        }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let name = "GlassKit-adaptation-\(formatter.string(from: Date())).json"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)

        do {
            try data.write(to: url, options: .atomic)
            exportURL = url
            exportError = nil
        } catch {
            exportError = error.localizedDescription
        }
    }

    private func saveVerification(note: String, outcomes: [String: VerificationOutcome]) {
        let verification = ClientVerification(
            schemeID: scheme.id,
            channel: scheme.channel,
            note: note,
            outcomes: outcomes
        )
        container.verificationStore.add(verification)
        container.auditLog.record(.clientVerified, subject: scheme.trimmedName.isEmpty ? scheme.channel.rawValue : scheme.trimmedName)
        showVerificationSheet = false
    }

    private func summary(for verification: ClientVerification) -> String {
        let counts = Dictionary(grouping: verification.outcomes.values, by: { $0 })
            .map { "\($0.key.localizedTitle.value(for: language)) \($0.value.count)" }
        return counts.isEmpty ? l10n.t(.adaptationNoVerifications) : counts.joined(separator: " · ")
    }
}

struct VerificationFormView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    let scheme: BeautyScheme
    let onSave: (String, [String: VerificationOutcome]) -> Void

    @State private var outcomes: [String: VerificationOutcome] = [:]
    @State private var note = ""

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }

    var body: some View {
        Form {
            Section {
                ForEach(ClientAdaptationArea.allCases) { area in
                    Picker(selection: outcomeBinding(for: area)) {
                        ForEach(VerificationOutcome.allCases) { outcome in
                            Text(outcome.localizedTitle.value(for: language)).tag(outcome)
                        }
                    } label: {
                        Text(area.title.value(for: language))
                    }
                }
            } footer: {
                Text(l10n.t(.adaptationManualDisclaimer))
            }

            Section(l10n.t(.adaptationNote)) {
                TextField(l10n.t(.adaptationNote), text: $note, axis: .vertical)
                    .lineLimit(2...5)
            }
        }
        .navigationTitle(l10n.t(.adaptationRecord))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(l10n.t(.commonCancel)) { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(l10n.t(.adaptationSave)) {
                    onSave(note, outcomes)
                    dismiss()
                }
            }
        }
    }

    private func outcomeBinding(for area: ClientAdaptationArea) -> Binding<VerificationOutcome> {
        Binding(
            get: { outcomes[area.rawValue] ?? .notTested },
            set: { outcomes[area.rawValue] = $0 }
        )
    }
}

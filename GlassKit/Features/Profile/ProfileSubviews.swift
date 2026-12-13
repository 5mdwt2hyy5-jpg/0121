import SwiftUI

struct LocalDataView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    @State private var files: [StoredFileInfo] = []
    @State private var activeAlert: LocalDataAlert?

    private var l10n: L10n { settings.l10n }

    private enum LocalDataAlert: Identifiable {
        case confirm(StorageKey)
        case failure

        var id: String {
            switch self {
            case .confirm(let key): "confirm-\(key.rawValue)"
            case .failure: "failure"
            }
        }
    }

    var body: some View {
        List {
            Section {
                if files.isEmpty {
                    Text(l10n.t(.profileDataFilesEmpty))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                } else {
                    ForEach(files) { file in
                        HStack(alignment: .firstTextBaseline) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(file.key.displayTitle.value(for: settings.language))
                                    .font(.subheadline)
                                Text(file.key.fileName)
                                    .font(.system(.caption, design: .monospaced))
                                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                            }
                            Spacer(minLength: GlassTheme.Spacing.sm)
                            Text(ByteCountFormatter.string(fromByteCount: file.size, countStyle: .file))
                                .font(.caption)
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                activeAlert = .confirm(file.key)
                            } label: {
                                Label(l10n.t(.commonDelete), systemImage: "trash")
                            }
                        }
                    }
                }
            } header: {
                Text(l10n.t(.profileDataFiles))
            } footer: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(l10n.t(.profileStoragePath))
                        .font(.caption.weight(.semibold))
                    Text(container.dataStore.locationDescription)
                        .font(.system(.caption2, design: .monospaced))
                        .textSelection(.enabled)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(l10n.t(.profileDataFiles))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { reloadFiles() }
        .alert(
            alertTitle,
            isPresented: Binding(
                get: { activeAlert != nil },
                set: { if !$0 { activeAlert = nil } }
            )
        ) {
            alertActions
        } message: {
            Text(alertMessage)
        }
    }

    private var alertTitle: String {
        switch activeAlert {
        case .confirm?: l10n.t(.profileDeleteFileConfirmTitle)
        case .failure?: l10n.t(.errorTitle)
        case nil: l10n.t(.errorTitle)
        }
    }

    private var alertMessage: String {
        switch activeAlert {
        case .confirm?: l10n.t(.profileDeleteFileConfirmMessage)
        case .failure?: l10n.t(.errorFileAccess)
        case nil: ""
        }
    }

    @ViewBuilder
    private var alertActions: some View {
        if case .some(.confirm(let key)) = activeAlert {
            Button(l10n.t(.commonDelete), role: .destructive) {
                delete(key)
            }
            Button(l10n.t(.commonCancel), role: .cancel) {
                activeAlert = nil
            }
        } else {
            Button(l10n.t(.commonDone), role: .cancel) {
                activeAlert = nil
            }
        }
    }

    private func reloadFiles() {
        files = container.dataStore.fileInfos()
    }

    private func delete(_ key: StorageKey) {
        do {
            try container.deleteDataFile(key)
            container.auditLog.record(.dataFileDeleted, subject: key.fileName)
            reloadFiles()
            activeAlert = nil
        } catch {
            activeAlert = .failure
        }
    }
}

struct BackupView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    @State private var backupURL: URL?
    @State private var showError = false

    private var l10n: L10n { settings.l10n }

    var body: some View {
        List {
            Section {
                Button {
                    createBackup()
                } label: {
                    Label(l10n.t(.profileBackupGenerate), systemImage: "square.and.arrow.up.on.square")
                }

                if let backupURL {
                    ShareLink(item: backupURL) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(l10n.t(.profileBackup))
                                .font(.subheadline)
                            Text(l10n.t(.profileBackupReady))
                                .font(.caption)
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                    }
                }
            } footer: {
                Text(l10n.t(.profileBackupNote))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(l10n.t(.profileBackup))
        .navigationBarTitleDisplayMode(.inline)
        .alert(l10n.t(.errorTitle), isPresented: $showError) {
            Button(l10n.t(.commonDone), role: .cancel) {}
        } message: {
            Text(l10n.t(.errorPersistence))
        }
    }

    private func createBackup() {
        do {
            let url = try container.backupService.writeBackup()
            backupURL = url
            container.auditLog.record(.backupExported, subject: url.lastPathComponent)
        } catch {
            showError = true
        }
    }
}

struct ActivityLogView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    private var l10n: L10n { settings.l10n }

    var body: some View {
        List {
            if container.auditLog.events.isEmpty {
                Text(l10n.t(.profileActivityEmpty))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } else {
                ForEach(container.auditLog.events) { event in
                    AuditEventRow(event: event)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(l10n.t(.profileActivity))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct RiskRecordsView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    private var l10n: L10n { settings.l10n }

    var body: some View {
        List {
            if container.auditLog.riskEvents.isEmpty {
                Text(l10n.t(.profileRiskEmpty))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } else {
                ForEach(container.auditLog.riskEvents) { event in
                    AuditEventRow(event: event)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(l10n.t(.profileRiskRecords))
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct AuditEventRow: View {
    @Environment(AppSettings.self) private var settings
    let event: AuditEvent

    private var l10n: L10n { settings.l10n }

    var body: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
            HStack(alignment: .firstTextBaseline) {
                Text(l10n.t(event.kind.titleKey))
                    .font(.subheadline)
                Spacer(minLength: GlassTheme.Spacing.sm)
                if let risk = event.riskLevel {
                    StatusPill(
                        text: risk.localizedTitle.value(for: settings.language),
                        tone: risk.pillTone
                    )
                }
            }
            Text(event.subject)
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
            Text(event.date.formatted(date: .abbreviated, time: .shortened))
                .font(.caption2)
                .foregroundStyle(GlassTheme.Palette.textTertiary)
        }
        .padding(.vertical, 2)
    }
}

struct AboutView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    private var l10n: L10n { settings.l10n }

    var body: some View {
        List {
            Section {
                InfoRow(label: l10n.t(.profileAboutVersion), value: version)
                InfoRow(label: l10n.t(.profileAboutBuild), value: build)
            }

            Section {
                Text(l10n.t(.profileAboutPrivacyBody))
                    .font(.footnote)
            } header: {
                Text(l10n.t(.profileAboutPrivacyTitle))
            }

            Section {
                Text(l10n.t(.profileAboutStageBody))
                    .font(.footnote)
            } header: {
                Text(l10n.t(.profileAboutStageTitle))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(l10n.t(.profileAbout))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var version: String {
        container.bundle.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
    }

    private var build: String {
        container.bundle.infoDictionary?["CFBundleVersion"] as? String ?? "—"
    }
}

import SwiftUI
import UIKit

struct PluginDetailView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    let record: PluginRecord

    @State private var showDeleteRecord = false
    @State private var showDeletePackage = false

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }
    private var manifest: PluginManifest { record.manifest }
    private var model: PluginsViewModel { container.pluginsModel }

    var body: some View {
        List {
            headerSection
            compatibilitySection
            packageSection
            dependencySection
            capabilitiesSection
            integritySection
            updateSection
            notesSection
            removalSection
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(manifest.name)
        .navigationBarTitleDisplayMode(.inline)
        .alert(
            l10n.t(.pluginsDeleteConfirmTitle),
            isPresented: $showDeleteRecord
        ) {
            Button(l10n.t(.pluginsRemove), role: .destructive) {
                model.remove(record)
                dismiss()
            }
            Button(l10n.t(.commonCancel), role: .cancel) {}
        } message: {
            Text(removalMessage)
        }
        .confirmationDialog(
            l10n.t(.pluginsDeletePackage),
            isPresented: $showDeletePackage,
            titleVisibility: .visible
        ) {
            Button(l10n.t(.commonDelete), role: .destructive) {
                model.removePackage(record)
            }
            Button(l10n.t(.commonCancel), role: .cancel) {}
        } message: {
            Text(l10n.t(.pluginsDeletePackageMessage))
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        Section {
            HStack(alignment: .firstTextBaseline) {
                Text(manifest.name)
                    .font(.headline)
                Spacer(minLength: GlassTheme.Spacing.sm)
                StatusPill(
                    text: manifest.riskLevel.localizedTitle.value(for: language),
                    tone: manifest.riskLevel.pillTone
                )
            }
            InfoRow(label: l10n.t(.pluginsVersion), value: manifest.version, monospaced: true)
            InfoRow(label: l10n.t(.pluginsAuthor), value: manifest.author)
            InfoRow(label: l10n.t(.pluginsSource), value: manifest.source)
            InfoRow(label: l10n.t(.pluginsSupportedIOS), value: manifest.minimumIOSVersion, monospaced: true)
            InfoRow(
                label: l10n.t(.pluginsImportedAt),
                value: record.importedAt.formatted(date: .abbreviated, time: .shortened)
            )
            InfoRow(label: l10n.t(.pluginsSourceFile), value: record.sourceFileName)
        }
    }

    // MARK: - Compatibility

    private var compatibilitySection: some View {
        let result = model.compatibility(for: record)

        return Section {
            HStack {
                Text(l10n.t(.pluginsCompatibility))
                    .font(.subheadline)
                Spacer()
                StatusPill(
                    text: result.status.localizedTitle.value(for: language),
                    tone: result.status.pillTone
                )
            }

            if result.issues.isEmpty {
                Text(result.status.localizedTitle.value(for: language))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } else {
                ForEach(result.issues) { issue in
                    VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                        HStack(alignment: .firstTextBaseline, spacing: GlassTheme.Spacing.xs) {
                            StatusPill(
                                text: issue.severity.localizedTitle.value(for: language),
                                tone: issue.severity.pillTone
                            )
                            Text(issue.message.value(for: language))
                                .font(.footnote)
                        }
                        Text(issue.resolution.value(for: language))
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                    .padding(.vertical, 2)
                }
            }
        } header: {
            Text(l10n.t(.pluginsCompatibility))
        }
    }

    // MARK: - Package

    private var packageSection: some View {
        Section {
            if let url = model.packageURL(for: record) {
                InfoRow(label: l10n.t(.pluginsPackageFile), value: url.lastPathComponent)
                if let size = model.packageSize(for: record) {
                    InfoRow(
                        label: l10n.t(.pluginsPackageSize),
                        value: ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
                    )
                }

                HStack {
                    Text(integrityLabel)
                        .font(.subheadline)
                    Spacer()
                    StatusPill(text: integrityLabel, tone: integrityTone)
                }

                if !record.payloadFiles.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(l10n.t(.pluginsPayloadFiles))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                        ForEach(record.payloadFiles.prefix(20), id: \.self) { path in
                            Text(path)
                                .font(.system(.caption2, design: .monospaced))
                        }
                    }
                }

                ShareLink(item: url) {
                    Label(l10n.t(.pluginsExportPackage), systemImage: "square.and.arrow.up")
                }

                Button(l10n.t(.pluginsDeletePackage), role: .destructive) {
                    showDeletePackage = true
                }
            } else {
                Text(l10n.t(.commonNone))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }
        } header: {
            Text(l10n.t(.pluginsPackageSection))
        } footer: {
            Text(l10n.t(.pluginsIntegrityUndeclared))
        }
    }

    private var integrityLabel: String {
        if record.integrityVerified == true {
            return l10n.t(.pluginsIntegrityVerified)
        }
        if record.integrityVerified == false {
            return l10n.t(.pluginsIntegrityMismatch)
        }
        return l10n.t(.pluginsIntegrityUndeclared)
    }

    private var integrityTone: StatusPill.Tone {
        if record.integrityVerified == true { return .success }
        if record.integrityVerified == false { return .danger }
        return .neutral
    }

    // MARK: - Dependencies

    private var dependencySection: some View {
        let dependencies = model.dependencies(for: record)
        let analysis = model.dependencyAnalysis
        let dependents = analysis.dependents(of: record.id)
        let issues = analysis.issues(for: record.id)

        return Section {
            if dependencies.isEmpty {
                Text(l10n.t(.commonNone))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } else {
                ForEach(dependencies) { entry in
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.dependency.id)
                                .font(.subheadline)
                            Text(entry.dependency.minimumVersion)
                                .font(.caption)
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                        Spacer(minLength: GlassTheme.Spacing.sm)
                        if let installed = entry.installed {
                            StatusPill(text: installed.version, tone: .success)
                        } else {
                            StatusPill(text: l10n.t(.commonNone), tone: .danger)
                        }
                    }
                }
            }

            if !dependents.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    Text(l10n.t(.pluginsDependents))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                    Text(dependents.joined(separator: "、"))
                        .font(.footnote)
                }
            }

            ForEach(issues) { issue in
                HStack(alignment: .firstTextBaseline, spacing: GlassTheme.Spacing.xs) {
                    StatusPill(
                        text: issue.kind.localizedTitle.value(for: language),
                        tone: issue.kind == .conflict ? .danger : .warning
                    )
                    Text(issue.message.value(for: language))
                        .font(.footnote)
                }
                .padding(.vertical, 2)
            }
        } header: {
            Text(l10n.t(.pluginsDependencies))
        }
    }

    // MARK: - Capabilities

    private var capabilitiesSection: some View {
        Section {
            if manifest.requiredEntitlements.isEmpty && manifest.requiredAppGroups.isEmpty {
                Text(l10n.t(.commonNone))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } else {
                ForEach(manifest.requiredEntitlements, id: \.self) { entitlement in
                    Text(entitlement)
                        .font(.system(.footnote, design: .monospaced))
                }
                ForEach(manifest.requiredAppGroups, id: \.self) { group in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(l10n.t(.pluginsAppGroups))
                            .font(.caption2)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                        Text(group)
                            .font(.system(.footnote, design: .monospaced))
                    }
                }
            }
        } header: {
            Text(l10n.t(.pluginsEntitlements))
        }
    }

    // MARK: - Integrity details

    private var integritySection: some View {
        Section {
            if manifest.integrity.isDeclared {
                InfoRow(label: l10n.t(.pluginsIntegrity), value: manifest.integrity.algorithm)
                Text(manifest.integrity.digest)
                    .font(.system(.caption2, design: .monospaced))
                    .textSelection(.enabled)
            } else {
                Text(l10n.t(.pluginsIntegrityUndeclared))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }
            if let computed = record.computedDigest {
                Text(computed)
                    .font(.system(.caption2, design: .monospaced))
                    .textSelection(.enabled)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }
        } header: {
            Text(l10n.t(.pluginsIntegrity))
        }
    }

    // MARK: - Update

    private var updateSection: some View {
        let status = model.updateStatus(for: record)

        return Section {
            if model.index == nil {
                Text(l10n.t(.pluginsNoUpdateInfo))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } else {
                if let latest = status.latestVersion {
                    InfoRow(label: l10n.t(.pluginsUpdateSection), value: latest, monospaced: true)
                }
                if status.isWithdrawn {
                    Text(l10n.t(.pluginsWithdrawnMessage))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.danger)
                }
            }
        } header: {
            Text(l10n.t(.pluginsUpdateSection))
        }
    }

    // MARK: - Notes

    @ViewBuilder
    private var notesSection: some View {
        if !manifest.installNotes.isEmpty || !manifest.uninstallNotes.isEmpty {
            Section {
                if !manifest.installNotes.isEmpty {
                    VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                        Text(l10n.t(.pluginsInstallNotes))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                        Text(manifest.installNotes)
                            .font(.footnote)
                    }
                }
                if !manifest.uninstallNotes.isEmpty {
                    VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                        Text(l10n.t(.pluginsUninstallNotes))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                        Text(manifest.uninstallNotes)
                            .font(.footnote)
                    }
                }
            }
        }
    }

    // MARK: - Removal

    private var removalSection: some View {
        Section {
            Button(l10n.t(.pluginsRemove), role: .destructive) {
                showDeleteRecord = true
            }
        } footer: {
            Text(l10n.t(.pluginsPlannedNote))
        }
    }

    private var removalMessage: String {
        let dependents = model.dependents(of: record)
        guard !dependents.isEmpty else {
            return l10n.t(.pluginsDeleteConfirmMessage)
        }
        return String(format: l10n.t(.pluginsRemoveWithDependents), dependents.joined(separator: "、"))
    }
}

struct ManifestFormatView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    @State private var didCopy = false

    private var l10n: L10n { settings.l10n }

    private var example: String {
        """
        {
          "id": "com.example.glass-theme",
          "name": "Glass Theme",
          "version": "1.0.0",
          "author": "example",
          "source": "https://example.com/plugin",
          "minimumIOSVersion": "17.0",
          "supportedWeChatVersions": ["8.0"],
          "supportedQQVersions": [],
          "dependencies": [
            { "id": "com.example.core", "minimumVersion": "1.0.0" }
          ],
          "requiredEntitlements": [],
          "requiredAppGroups": [],
          "conflictsWith": ["com.example.other-theme"],
          "riskLevel": "high",
          "integrity": {
            "algorithm": "sha256",
            "digest": "sha256:…"
          },
          "installNotes": "…",
          "uninstallNotes": "…"
        }
        """
    }

    var body: some View {
        List {
            Section {
                Text(l10n.t(.pluginsManifestFormatNote))
                    .font(.footnote)
            }
            Section {
                Text(example)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
            }
            Section {
                Button {
                    UIPasteboard.general.string = example
                    didCopy = true
                } label: {
                    Label(
                        didCopy ? l10n.t(.commonCopied) : l10n.t(.pluginsCopyExample),
                        systemImage: didCopy ? "checkmark" : "doc.on.doc"
                    )
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(l10n.t(.pluginsManifestFormatTitle))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(l10n.t(.commonClose)) { dismiss() }
            }
        }
    }
}

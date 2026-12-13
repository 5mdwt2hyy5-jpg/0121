import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct PluginsView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    @State private var showImporter = false
    @State private var showFormatSheet = false
    @State private var pendingDeletion: PluginRecord?
    @State private var showImportError = false

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }
    private var model: PluginsViewModel { container.pluginsModel }

    var body: some View {
        NavigationStack {
            List {
                pluginsSection
                importSection
                plannedSection
            }
            .scrollContentBackground(.hidden)
            .background(ScreenBackground())
            .navigationTitle(l10n.t(.pluginsTitle))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showImporter = true
                    } label: {
                        Image(systemName: "square.and.arrow.down")
                    }
                    .accessibilityLabel(l10n.t(.pluginsImportButton))
                }
            }
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    guard let url = urls.first else { return }
                    if !model.importManifest(from: url) {
                        showImportError = true
                    }
                case .failure:
                    showImportError = true
                }
            }
            .sheet(isPresented: $showFormatSheet) {
                NavigationStack {
                    ManifestFormatView()
                        .environment(container)
                        .environment(container.settings)
                }
            }
            .alert(
                l10n.t(.pluginsImportFailedTitle),
                isPresented: $showImportError
            ) {
                Button(l10n.t(.commonDone), role: .cancel) {
                    model.clearImportError()
                }
            } message: {
                Text(importErrorMessage)
            }
            .confirmationDialog(
                l10n.t(.pluginsDeleteConfirmTitle),
                isPresented: Binding(
                    get: { pendingDeletion != nil },
                    set: { if !$0 { pendingDeletion = nil } }
                ),
                titleVisibility: .visible,
                presenting: pendingDeletion
            ) { record in
                Button(l10n.t(.pluginsRemove), role: .destructive) {
                    model.remove(record)
                    pendingDeletion = nil
                }
                Button(l10n.t(.commonCancel), role: .cancel) {
                    pendingDeletion = nil
                }
            } message: { _ in
                Text(l10n.t(.pluginsDeleteConfirmMessage))
            }
        }
    }

    private var pluginsSection: some View {
        Section {
            if model.records.isEmpty {
                EmptyStateView(
                    systemImage: "puzzlepiece.extension",
                    title: l10n.t(.pluginsEmptyTitle),
                    message: l10n.t(.pluginsEmptyMessage)
                )
            } else {
                ForEach(model.records) { record in
                    NavigationLink {
                        PluginDetailView(record: record)
                    } label: {
                        pluginRow(record)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            pendingDeletion = record
                        } label: {
                            Label(l10n.t(.commonDelete), systemImage: "trash")
                        }
                    }
                }
            }
        } header: {
            Text(l10n.t(.pluginsMySection))
        }
    }

    private func pluginRow(_ record: PluginRecord) -> some View {
        let compatibility = model.compatibility(for: record)

        return VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
            HStack(alignment: .firstTextBaseline) {
                Text(record.manifest.name)
                    .font(.subheadline.weight(.medium))
                Text(record.manifest.version)
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                Spacer(minLength: GlassTheme.Spacing.sm)
                StatusPill(
                    text: record.manifest.riskLevel.localizedTitle.value(for: language),
                    tone: record.manifest.riskLevel.pillTone
                )
            }
            HStack(spacing: GlassTheme.Spacing.xs) {
                Text(record.manifest.author)
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                Spacer(minLength: GlassTheme.Spacing.sm)
                StatusPill(
                    text: compatibility.status.localizedTitle.value(for: language),
                    tone: compatibility.status.pillTone
                )
            }
        }
        .padding(.vertical, 2)
    }

    private var importSection: some View {
        Section {
            Button {
                showImporter = true
            } label: {
                Label(l10n.t(.pluginsImportButton), systemImage: "square.and.arrow.down")
            }
            Button {
                showFormatSheet = true
            } label: {
                Label(l10n.t(.pluginsManifestFormatTitle), systemImage: "doc.text.magnifyingglass")
            }
        } header: {
            Text(l10n.t(.pluginsImportButton))
        } footer: {
            Text(l10n.t(.pluginsImportHint))
        }
    }

    private var plannedSection: some View {
        Section {
            PlannedFeatureNote(
                title: l10n.t(.pluginsPlannedTitle),
                detail: l10n.t(.pluginsPlannedNote),
                stage: l10n.t(.stageFour)
            )
        }
    }

    private var importErrorMessage: String {
        switch model.importError {
        case .invalidPluginManifest?:
            l10n.t(.errorInvalidManifest)
        case .fileAccessDenied?, .storageUnavailable?, .encodingFailed?, .decodingFailed?,
             .unsupportedOperation?, .invalidSchemeDocument?, .invalidAsset?:
            l10n.t(.errorFileAccess)
        case nil:
            l10n.t(.errorGeneric)
        }
    }
}

struct PluginDetailView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    let record: PluginRecord

    @State private var showDeleteConfirmation = false

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }
    private var manifest: PluginManifest { record.manifest }

    var body: some View {
        List {
            headerSection
            compatibilitySection
            dependenciesSection
            capabilitiesSection
            integritySection
            notesSection
            removalSection
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(manifest.name)
        .navigationBarTitleDisplayMode(.inline)
        .alert(
            l10n.t(.pluginsDeleteConfirmTitle),
            isPresented: $showDeleteConfirmation
        ) {
            Button(l10n.t(.pluginsRemove), role: .destructive) {
                container.pluginsModel.remove(record)
            }
            Button(l10n.t(.commonCancel), role: .cancel) {}
        } message: {
            Text(l10n.t(.pluginsDeleteConfirmMessage))
        }
    }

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

    private var compatibilitySection: some View {
        let result = container.pluginsModel.compatibility(for: record)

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

    private var dependenciesSection: some View {
        let dependencies = container.pluginsModel.dependencies(for: record)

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
        } header: {
            Text(l10n.t(.pluginsDependencies))
        }
    }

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

    private var integritySection: some View {
        Section {
            if manifest.integrity.isDeclared {
                InfoRow(label: l10n.t(.pluginsIntegrity), value: manifest.integrity.algorithm)
                Text(manifest.integrity.digest)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
                Text(l10n.t(.pluginsIntegrityUnverified))
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } else {
                Text(l10n.t(.pluginsIntegrityUnverified))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }
        } header: {
            Text(l10n.t(.pluginsIntegrity))
        }
    }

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

    private var removalSection: some View {
        Section {
            Button(l10n.t(.pluginsRemove), role: .destructive) {
                showDeleteConfirmation = true
            }
        } footer: {
            Text(l10n.t(.pluginsPlannedNote))
        }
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
          "supportedWeChatVersions": ["8.0.50"],
          "supportedQQVersions": [],
          "dependencies": [
            { "id": "com.example.core", "minimumVersion": "1.0.0" }
          ],
          "requiredEntitlements": [],
          "requiredAppGroups": [],
          "riskLevel": "high",
          "integrity": { "algorithm": "sha256", "digest": "…" },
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

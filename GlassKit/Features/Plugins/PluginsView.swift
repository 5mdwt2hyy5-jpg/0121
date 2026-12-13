import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct PluginsView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    @State private var filter: PluginFilter = .all
    @State private var showImporter = false
    @State private var pendingKind: ImportKind = .manifest
    @State private var showFormatSheet = false
    @State private var activeAlert: PluginAlert?

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }
    private var model: PluginsViewModel { container.pluginsModel }

    enum PluginFilter: String, CaseIterable, Identifiable {
        case all
        case wechat
        case qq
        case douyin

        var id: String { rawValue }

        func title(_ l10n: L10n, _ language: AppLanguage) -> String {
            switch self {
            case .all: l10n.t(.pluginsFilterAll)
            case .wechat: SocialChannel.wechat.displayName.value(for: language)
            case .qq: SocialChannel.qq.displayName.value(for: language)
            case .douyin: SocialChannel.douyin.displayName.value(for: language)
            }
        }
    }

    enum ImportKind {
        case manifest
        case package
        case index
    }

    enum PluginAlert: Identifiable {
        case importFailure
        case indexFailure
        case delete(PluginRecord)

        var id: String {
            switch self {
            case .importFailure: "import"
            case .indexFailure: "index"
            case .delete(let record): "delete-\(record.id)"
            }
        }
    }

    private var filteredRecords: [PluginRecord] {
        model.records.filter { record in
            switch filter {
            case .all: return true
            case .wechat: return !record.manifest.supportedWeChatVersions.isEmpty
            case .qq: return !record.manifest.supportedQQVersions.isEmpty
            case .douyin: return !record.manifest.supportedDouyinVersions.isEmpty
            }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    RiskNoticeBanner(text: l10n.t(.riskBanner))
                }
                filterSection
                pluginsSection
                indexSection
                importSection
            }
            .scrollContentBackground(.hidden)
            .background(ScreenBackground())
            .navigationTitle(l10n.t(.pluginsTitle))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            pendingKind = .manifest
                            showImporter = true
                        } label: {
                            Label(l10n.t(.pluginsImportButton), systemImage: "doc")
                        }
                        Button {
                            pendingKind = .package
                            showImporter = true
                        } label: {
                            Label(l10n.t(.pluginsImportPackage), systemImage: "shippingbox")
                        }
                        Button {
                            pendingKind = .index
                            showImporter = true
                        } label: {
                            Label(l10n.t(.pluginsImportIndex), systemImage: "arrow.triangle.2.circlepath")
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.data, .zip, .json],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    guard let url = urls.first else { return }
                    handleImport(url)
                case .failure:
                    activeAlert = pendingKind == .index ? .indexFailure : .importFailure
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
    }

    // MARK: - Sections

    private var filterSection: some View {
        Section {
            Picker(selection: $filter) {
                ForEach(PluginFilter.allCases) { filter in
                    Text(filter.title(l10n, language)).tag(filter)
                }
            } label: {
                Text(l10n.t(.pluginsMySection))
            }
            .pickerStyle(.segmented)
        }
    }

    private var pluginsSection: some View {
        Section {
            if filteredRecords.isEmpty {
                EmptyStateView(
                    systemImage: "puzzlepiece.extension",
                    title: l10n.t(.pluginsEmptyTitle),
                    message: l10n.t(.pluginsEmptyMessage)
                )
            } else {
                ForEach(filteredRecords) { record in
                    NavigationLink {
                        PluginDetailView(record: record)
                    } label: {
                        pluginRow(record)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            activeAlert = .delete(record)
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
        let update = model.updateStatus(for: record)
        let issues = model.dependencyAnalysis.issues(for: record.id)

        return VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: GlassTheme.Spacing.xs) {
                Text(record.manifest.name)
                    .font(.subheadline.weight(.medium))
                Text(record.manifest.version)
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                Spacer(minLength: GlassTheme.Spacing.sm)
                if update.isWithdrawn {
                    StatusPill(text: l10n.t(.pluginsWithdrawn), tone: .danger)
                }
            }

            HStack(spacing: GlassTheme.Spacing.xxs) {
                StatusPill(
                    text: record.manifest.riskLevel.localizedTitle.value(for: language),
                    tone: record.manifest.riskLevel.pillTone
                )
                StatusPill(
                    text: compatibility.status.localizedTitle.value(for: language),
                    tone: compatibility.status.pillTone
                )
                if update.isOutdated, let latest = update.latestVersion {
                    StatusPill(text: String(format: l10n.t(.pluginsUpdateAvailable), latest), tone: .info)
                }
                if !issues.isEmpty {
                    StatusPill(text: "\(issues.count)", tone: .warning)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(.vertical, 2)
    }

    private var indexSection: some View {
        Section {
            if let index = model.index {
                InfoRow(label: l10n.t(.pluginsIndexSource), value: index.sourceName ?? model.indexSourceFileName ?? "—")
                InfoRow(
                    label: l10n.t(.pluginsIndexImportedAt),
                    value: model.indexImportedAt?.formatted(date: .abbreviated, time: .shortened) ?? "—"
                )
                InfoRow(label: l10n.t(.pluginsIndexEntries), value: "\(index.entries.count)")
                ForEach(recordsWithUpdates) { record in
                    HStack(alignment: .firstTextBaseline) {
                        Text(record.manifest.name)
                            .font(.subheadline)
                        Spacer()
                        if let status = model.updateStatus(for: record).latestVersion {
                            StatusPill(
                                text: String(format: l10n.t(.pluginsUpdateAvailable), status),
                                tone: .info
                            )
                        }
                    }
                }
                Button {
                    pendingKind = .index
                    showImporter = true
                } label: {
                    Label(l10n.t(.pluginsImportIndex), systemImage: "arrow.triangle.2.circlepath")
                }
            } else {
                EmptyStateView(
                    systemImage: "arrow.triangle.2.circlepath",
                    title: l10n.t(.pluginsUpdateSection),
                    message: l10n.t(.pluginsNoUpdateInfo)
                )
                Button {
                    pendingKind = .index
                    showImporter = true
                } label: {
                    Label(l10n.t(.pluginsImportIndex), systemImage: "arrow.triangle.2.circlepath")
                }
            }
        } header: {
            Text(l10n.t(.pluginsUpdateSection))
        } footer: {
            Text(l10n.t(.pluginsImportHint))
        }
    }

    private var recordsWithUpdates: [PluginRecord] {
        model.records.filter { record in
            let status = model.updateStatus(for: record)
            return status.isOutdated || status.isWithdrawn
        }
    }

    private var importSection: some View {
        Section {
            Button {
                pendingKind = .manifest
                showImporter = true
            } label: {
                Label(l10n.t(.pluginsImportButton), systemImage: "doc")
            }
            Button {
                pendingKind = .package
                showImporter = true
            } label: {
                Label(l10n.t(.pluginsImportPackage), systemImage: "shippingbox")
            }
            Button {
                showFormatSheet = true
            } label: {
                Label(l10n.t(.pluginsManifestFormatTitle), systemImage: "doc.text.magnifyingglass")
            }
        } header: {
            Text(l10n.t(.commonAdd))
        } footer: {
            Text(l10n.t(.pluginsPlannedNote))
        }
    }

    // MARK: - Actions

    private func handleImport(_ url: URL) {
        switch pendingKind {
        case .manifest:
            if !model.importManifest(from: url) { activeAlert = .importFailure }
        case .package:
            if !model.importPackage(from: url) { activeAlert = .importFailure }
        case .index:
            if !model.importIndex(from: url) { activeAlert = .indexFailure }
        }
    }

    private var alertTitle: String {
        switch activeAlert {
        case .delete?: l10n.t(.pluginsDeleteConfirmTitle)
        case .importFailure?: l10n.t(.pluginsImportFailedTitle)
        case .indexFailure?: l10n.t(.errorTitle)
        case nil: l10n.t(.errorTitle)
        }
    }

    private var alertMessage: String {
        switch activeAlert {
        case .delete(let record)?:
            let dependents = model.dependents(of: record)
            if dependents.isEmpty {
                return l10n.t(.pluginsDeleteConfirmMessage)
            }
            return String(format: l10n.t(.pluginsRemoveWithDependents), dependents.joined(separator: "、"))
        case .importFailure?:
            return importErrorMessage
        case .indexFailure?:
            return model.indexError?.localizedDescription ?? l10n.t(.errorInvalidManifest)
        case nil:
            return ""
        }
    }

    private var importErrorMessage: String {
        switch model.importError {
        case .pluginIntegrityMismatch?:
            l10n.t(.errorPluginIntegrity)
        case .invalidPluginManifest?:
            l10n.t(.errorInvalidManifest)
        case .fileAccessDenied?, .storageUnavailable?, .encodingFailed?, .decodingFailed?,
             .unsupportedOperation?, .invalidSchemeDocument?, .invalidAsset?:
            l10n.t(.errorFileAccess)
        case nil:
            l10n.t(.errorGeneric)
        }
    }

    @ViewBuilder
    private var alertActions: some View {
        if case .some(.delete(let record)) = activeAlert {
            Button(l10n.t(.commonDelete), role: .destructive) {
                model.remove(record)
                activeAlert = nil
            }
            Button(l10n.t(.commonCancel), role: .cancel) {
                activeAlert = nil
            }
        } else {
            Button(l10n.t(.commonDone), role: .cancel) {
                model.clearImportError()
                model.clearIndexError()
                activeAlert = nil
            }
        }
    }
}

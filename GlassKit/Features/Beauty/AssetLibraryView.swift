import PhotosUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct AssetLibraryView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    @State private var kind: BeautyAssetKind = .wallpaper
    @State private var photoItem: PhotosPickerItem?
    @State private var showFileImporter = false
    @State private var activeAlert: AssetAlert?

    private var l10n: L10n { settings.l10n }

    private enum AssetAlert: Identifiable {
        case confirmDelete(BeautyAsset)
        case failure(String)

        var id: String {
            switch self {
            case .confirmDelete(let asset): "delete-\(asset.id.uuidString)"
            case .failure: "failure"
            }
        }
    }

    private var assets: [BeautyAsset] {
        container.assetLibrary.assets(for: kind)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: GlassTheme.Spacing.lg) {
                Picker(selection: $kind) {
                    ForEach(BeautyAssetKind.allCases) { kind in
                        Text(kind.localizedTitle.value(for: settings.language)).tag(kind)
                    }
                } label: {
                    Text(l10n.t(.beautyAssetsSection))
                }
                .pickerStyle(.segmented)

                if assets.isEmpty {
                    GlassCard {
                        EmptyStateView(
                            systemImage: "photo.on.rectangle",
                            title: l10n.t(.beautyAssetsEmptyTitle),
                            message: l10n.t(.beautyAssetsEmptyMessage)
                        )
                    }
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: GlassTheme.Spacing.sm)], spacing: GlassTheme.Spacing.sm) {
                        ForEach(assets) { asset in
                            thumbnail(for: asset)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        activeAlert = .confirmDelete(asset)
                                    } label: {
                                        Label(l10n.t(.commonDelete), systemImage: "trash")
                                    }
                                }
                        }
                    }
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
                        PhotosPicker(selection: $photoItem, matching: .images) {
                            Label(l10n.t(.beautyAssetImportPhotos), systemImage: "photo")
                                .font(.subheadline)
                        }
                        .buttonStyle(.bordered)
                        .tint(GlassTheme.Palette.accent)

                        Button {
                            showFileImporter = true
                        } label: {
                            Label(l10n.t(.beautyAssetImportFiles), systemImage: "folder")
                                .font(.subheadline)
                        }
                        .buttonStyle(.bordered)
                        .tint(GlassTheme.Palette.accent)

                        Text(l10n.t(.beautyAssetsEmptyMessage))
                            .font(.caption)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                }
            }
            .padding(.horizontal, GlassTheme.Layout.contentPadding)
            .padding(.vertical, GlassTheme.Spacing.md)
            .frame(maxWidth: GlassTheme.Layout.maxContentWidth, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(ScreenBackground())
        .navigationTitle(l10n.t(.beautyAssetsSection))
        .navigationBarTitleDisplayMode(.inline)
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.image],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                importFile(url)
            case .failure(let error):
                activeAlert = .failure(error.localizedDescription)
            }
        }
        .onChange(of: photoItem) { _, newItem in
            guard let newItem else { return }
            loadPhoto(newItem)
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

    private func thumbnail(for asset: BeautyAsset) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: GlassTheme.Radius.md, style: .continuous)
                .fill(Color(uiColor: .secondarySystemBackground))

            if let image = container.assetLibrary.image(for: asset) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "photo")
                    .foregroundStyle(GlassTheme.Palette.textTertiary)
            }
        }
        .frame(height: 104)
        .clipShape(RoundedRectangle(cornerRadius: GlassTheme.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: GlassTheme.Radius.md, style: .continuous)
                .strokeBorder(GlassTheme.Palette.stroke, lineWidth: 0.5)
        )
        .overlay(alignment: .bottomLeading) {
            Text(asset.originalName)
                .font(.caption2)
                .lineLimit(1)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(6)
        }
    }

    private var alertTitle: String {
        switch activeAlert {
        case .confirmDelete?: l10n.t(.beautyAssetDeleteConfirmTitle)
        case .failure?: l10n.t(.errorTitle)
        case nil: l10n.t(.errorTitle)
        }
    }

    private var alertMessage: String {
        switch activeAlert {
        case .confirmDelete?: l10n.t(.beautyAssetDeleteConfirmMessage)
        case .failure(let message)?: message
        case nil: ""
        }
    }

    @ViewBuilder
    private var alertActions: some View {
        if case .some(.confirmDelete(let asset)) = activeAlert {
            Button(l10n.t(.commonDelete), role: .destructive) {
                delete(asset)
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

    private func loadPhoto(_ item: PhotosPickerItem) {
        Task {
            defer { photoItem = nil }
            guard let data = try? await item.loadTransferable(type: Data.self) else {
                activeAlert = .failure(l10n.t(.errorInvalidAsset))
                return
            }
            store(data: data, name: item.itemIdentifier ?? "photo")
        }
    }

    private func importFile(_ url: URL) {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didAccess { url.stopAccessingSecurityScopedResource() }
        }

        do {
            let data = try Data(contentsOf: url)
            store(data: data, name: url.deletingPathExtension().lastPathComponent)
        } catch {
            activeAlert = .failure(l10n.t(.errorInvalidAsset))
        }
    }

    private func store(data: Data, name: String) {
        do {
            let asset = try container.assetLibrary.importImage(data: data, kind: kind, originalName: name)
            container.auditLog.record(.assetImported, subject: asset.originalName)
        } catch let error as AppError {
            activeAlert = .failure(error.localizedDescription)
        } catch {
            activeAlert = .failure(l10n.t(.errorInvalidAsset))
        }
    }

    private func delete(_ asset: BeautyAsset) {
        do {
            try container.assetLibrary.delete(asset)
            container.auditLog.record(.assetDeleted, subject: asset.originalName)
            activeAlert = nil
        } catch let error as AppError {
            activeAlert = .failure(error.localizedDescription)
        } catch {
            activeAlert = .failure(l10n.t(.errorFileAccess))
        }
    }
}

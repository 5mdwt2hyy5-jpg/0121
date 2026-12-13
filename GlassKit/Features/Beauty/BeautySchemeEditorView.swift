import SwiftUI

struct BeautySchemeEditorView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    @State private var draft: BeautyScheme
    @State private var showDeleteConfirmation = false
    @State private var saveErrorMessage: String?

    let isNew: Bool

    init(scheme: BeautyScheme, isNew: Bool) {
        _draft = State(initialValue: scheme)
        self.isNew = isNew
    }

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }

    var body: some View {
        Form {
            Section {
                HStack {
                    Text(l10n.t(.beautySchemeChannel))
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                    Spacer()
                    Text(draft.channel.displayName.value(for: language))
                }
                TextField(l10n.t(.beautyEditorNamePlaceholder), text: $draft.name)
                    .textInputAutocapitalization(.never)
            } header: {
                Text(l10n.t(.beautyEditorName))
            } footer: {
                if let saveErrorMessage {
                    Text(saveErrorMessage)
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.danger)
                }
            }

            Section {
                Picker(selection: $draft.font) {
                    ForEach(BeautyFontStyle.allCases) { style in
                        Text(style.localizedTitle.value(for: language)).tag(style)
                    }
                } label: {
                    Text(l10n.t(.beautyEditorFont))
                }

                Picker(selection: $draft.accent) {
                    ForEach(BeautyAccent.allCases) { accent in
                        Text(accent.localizedTitle.value(for: language)).tag(accent)
                    }
                } label: {
                    Text(l10n.t(.beautyEditorAccent))
                }

                Picker(selection: $draft.background) {
                    ForEach(BeautyBackground.allCases) { background in
                        Text(background.localizedTitle.value(for: language)).tag(background)
                    }
                } label: {
                    Text(l10n.t(.beautyEditorBackground))
                }
            } header: {
                Text(l10n.t(.beautyEditorFont))
            }

            Section {
                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                    HStack {
                        Text(l10n.t(.beautyEditorRadius))
                        Spacer()
                        Text("\(Int(draft.cornerRadius)) pt")
                            .monospacedDigit()
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                    Slider(
                        value: $draft.cornerRadius,
                        in: BeautyScheme.cornerRadiusRange,
                        step: 1
                    )
                }
                Button(l10n.t(.beautyEditorReset)) {
                    draft.applyDefaults()
                }
            } header: {
                Text(l10n.t(.beautyEditorRadius))
            }

            Section {
                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                    HStack {
                        Text(l10n.t(.beautyFontScale))
                        Spacer()
                        Text("\(Int((draft.fontScale * 100).rounded()))%")
                            .monospacedDigit()
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                    Slider(
                        value: $draft.fontScale,
                        in: BeautyScheme.fontScaleRange,
                        step: 0.05
                    )
                }
            } header: {
                Text(l10n.t(.beautyFontScale))
            }

            Section {
                Picker(selection: $draft.backgroundAssetID) {
                    Text(l10n.t(.commonNone)).tag(UUID?.none)
                    ForEach(container.assetLibrary.assets(for: .wallpaper)) { asset in
                        Text(asset.originalName).tag(Optional(asset.id))
                    }
                } label: {
                    Text(l10n.t(.beautyWallpaper))
                }

                Picker(selection: $draft.iconAssetID) {
                    Text(l10n.t(.commonNone)).tag(UUID?.none)
                    ForEach(container.assetLibrary.assets(for: .icon)) { asset in
                        Text(asset.originalName).tag(Optional(asset.id))
                    }
                } label: {
                    Text(l10n.t(.beautyIcon))
                }

                NavigationLink {
                    AssetLibraryView()
                } label: {
                    Label(l10n.t(.beautyAssetsSection), systemImage: "photo.on.rectangle")
                }
            } header: {
                Text(l10n.t(.beautyAssetsSection))
            }

            Section {
                BeautyPreviewCard(scheme: draft)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            } header: {
                Text(l10n.t(.beautyPreviewBadge))
            }

            if !isNew {
                Section {
                    Button(l10n.t(.commonDelete), role: .destructive) {
                        showDeleteConfirmation = true
                    }
                }
            }
        }
        .navigationTitle(isNew ? l10n.t(.beautyEditorTitleNew) : l10n.t(.beautyEditorTitleEdit))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(l10n.t(.commonCancel)) { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(l10n.t(.commonSave)) { save() }
                    .disabled(!draft.isValid)
            }
        }
        .alert(
            l10n.t(.beautyDeleteConfirmTitle),
            isPresented: $showDeleteConfirmation
        ) {
            Button(l10n.t(.commonDelete), role: .destructive) {
                container.beautyModel.delete(draft)
                dismiss()
            }
            Button(l10n.t(.commonCancel), role: .cancel) {}
        } message: {
            Text(l10n.t(.beautyDeleteConfirmMessage))
        }
    }

    private func save() {
        switch container.beautyModel.save(draft) {
        case .created, .updated:
            saveErrorMessage = nil
            dismiss()
        case .invalidName:
            saveErrorMessage = l10n.t(.beautyNameRequired)
        case .failed:
            saveErrorMessage = container.beautyModel.lastError?.localizedDescription
                ?? l10n.t(.errorPersistence)
        }
    }
}

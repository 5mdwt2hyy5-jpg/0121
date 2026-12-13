import SwiftUI

struct RiskLibraryView: View {
    @Environment(AppSettings.self) private var settings
    private var l10n: L10n { settings.l10n }

    var body: some View {
        List {
            Section {
                Text(l10n.t(.riskLibrarySubtitle))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }

            ForEach(RiskLevel.allCases) { level in
                let items = RiskCatalog.items(at: level)
                if !items.isEmpty {
                    Section {
                        ForEach(items) { item in
                            NavigationLink {
                                RiskDetailView(item: item)
                            } label: {
                                HStack(alignment: .firstTextBaseline) {
                                    Text(item.title.value(for: settings.language))
                                        .font(.subheadline)
                                    Spacer(minLength: GlassTheme.Spacing.sm)
                                    StatusPill(
                                        text: level.localizedTitle.value(for: settings.language),
                                        tone: level.pillTone
                                    )
                                }
                            }
                        }
                    } header: {
                        Text(level.localizedTitle.value(for: settings.language))
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(l10n.t(.riskLibraryTitle))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct RiskDetailView: View {
    @Environment(AppSettings.self) private var settings
    let item: RiskItem

    private var l10n: L10n { settings.l10n }

    var body: some View {
        List {
            Section {
                HStack(alignment: .firstTextBaseline) {
                    Text(item.title.value(for: settings.language))
                        .font(.headline)
                    Spacer(minLength: GlassTheme.Spacing.sm)
                    StatusPill(
                        text: item.level.localizedTitle.value(for: settings.language),
                        tone: item.level.pillTone
                    )
                }
                Text(item.category.localizedTitle.value(for: settings.language))
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }

            Section {
                Text(item.whatItIs.value(for: settings.language))
            } header: {
                Text(l10n.t(.riskWhatItIs))
            }

            Section {
                Text(item.consequences.value(for: settings.language))
            } header: {
                Text(l10n.t(.riskConsequences))
            }

            Section {
                HStack {
                    Text(item.isRecoverable ? l10n.t(.riskRecoverableYes) : l10n.t(.riskRecoverableNo))
                    Spacer()
                    StatusPill(
                        text: item.isRecoverable ? l10n.t(.riskRecoverableYes) : l10n.t(.riskRecoverableNo),
                        tone: item.isRecoverable ? .success : .danger
                    )
                }
                Text(item.recovery.value(for: settings.language))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } header: {
                Text(l10n.t(.riskRecoverable))
            }

            Section {
                Text(item.backupAdvice.value(for: settings.language))
            } header: {
                Text(l10n.t(.riskBackup))
            }

            Section {
                Text(item.recommendedAction.value(for: settings.language))
            } header: {
                Text(l10n.t(.riskRecommended))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(l10n.t(.riskTitle))
        .navigationBarTitleDisplayMode(.inline)
    }
}

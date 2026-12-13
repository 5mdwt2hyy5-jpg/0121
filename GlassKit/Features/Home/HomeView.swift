import SwiftUI

struct HomeView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    private var model: HomeViewModel { container.homeModel }
    private var l10n: L10n { settings.l10n }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xl) {
                    Text(l10n.t(.homeSubtitle))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)

                    deviceSection
                    socialSection
                    statusSection
                    recordsSection
                    riskSection
                    quickSection
                }
                .padding(.horizontal, GlassTheme.Layout.contentPadding)
                .padding(.top, GlassTheme.Spacing.xs)
                .padding(.bottom, GlassTheme.Spacing.xl)
                .frame(maxWidth: GlassTheme.Layout.maxContentWidth, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .background(ScreenBackground())
            .navigationTitle(l10n.t(.homeTitle))
            .refreshable {
                await MainActor.run { model.refresh() }
            }
            .onAppear { model.refresh() }
        }
    }

    private var deviceSection: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            SectionHeader(title: l10n.t(.homeDeviceSection))
            GlassCard {
                if let device = model.device {
                    VStack(spacing: GlassTheme.Spacing.sm) {
                        InfoRow(label: l10n.t(.homeDeviceModel), value: device.model)
                        DividerLine()
                        InfoRow(label: l10n.t(.homeDeviceIdentifier), value: device.machineIdentifier, monospaced: true)
                        DividerLine()
                        InfoRow(label: l10n.t(.homeDeviceSystem), value: device.systemDescription)
                        DividerLine()
                        InfoRow(
                            label: l10n.t(.homeDeviceEnvironment),
                            value: device.isSimulator ? l10n.t(.homeDeviceSimulator) : l10n.t(.homeDevicePhysical)
                        )
                    }
                } else {
                    Text(l10n.t(.commonNotDetected))
                        .font(.subheadline)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
            }
        }
    }

    private var socialSection: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            SectionHeader(title: l10n.t(.homeSocialSection))
            GlassCard {
                VStack(spacing: GlassTheme.Spacing.sm) {
                    socialRow(.wechat)
                    DividerLine()
                    socialRow(.qq)
                    DividerLine()
                    socialRow(.douyin)
                }
            }
            Text(l10n.t(.homeSocialNote))
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func socialRow(_ channel: SocialChannel) -> some View {
        let presence = model.presence(for: channel)
        let isInstalled = presence?.isInstalled == true

        return HStack(alignment: .firstTextBaseline, spacing: GlassTheme.Spacing.sm) {
            VStack(alignment: .leading, spacing: 2) {
                Text(channel.displayName.value(for: settings.language))
                    .font(.subheadline.weight(.medium))
                if isInstalled {
                    Text(l10n.t(.homeSocialVersionUnavailable))
                        .font(.caption)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
            }
            Spacer(minLength: GlassTheme.Spacing.sm)
            StatusPill(
                text: isInstalled ? l10n.t(.homeSocialInstalled) : l10n.t(.homeSocialMissing),
                tone: isInstalled ? .success : .neutral
            )
        }
        .accessibilityElement(children: .combine)
    }

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            SectionHeader(title: l10n.t(.homeStatusSection))
            GlassCard {
                VStack(spacing: GlassTheme.Spacing.sm) {
                    InfoRow(
                        label: l10n.t(.homeStatusPlugins),
                        value: String(format: l10n.t(.homeStatusPluginsValue), model.pluginCount)
                    )
                    DividerLine()
                    InfoRow(
                        label: l10n.t(.homeStatusSchemes),
                        value: String(format: l10n.t(.homeStatusSchemesValue), model.schemeCount)
                    )
                    DividerLine()
                    StatusRow(
                        label: l10n.t(.homeStatusSigning),
                        value: signingTitle,
                        tone: model.signing?.kind.pillTone ?? .neutral
                    )
                    DividerLine()
                    StatusRow(
                        label: l10n.t(.homeStatusCompatibility),
                        value: model.compatibilityStatus.localizedTitle.value(for: settings.language),
                        tone: model.compatibilityStatus.pillTone
                    )
                }
            }
            Text(l10n.t(.signingEnvironmentNote))
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var signingTitle: String {
        guard let signing = model.signing else {
            return l10n.t(.commonNotDetected)
        }
        return signing.kind.title.value(for: settings.language)
    }

    private var recordsSection: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            SectionHeader(title: l10n.t(.homeRecordsSection))
            GlassCard {
                if model.recentAnalyses.isEmpty {
                    EmptyStateView(
                        systemImage: "doc.text.magnifyingglass",
                        title: l10n.t(.homeRecordsEmptyTitle),
                        message: l10n.t(.homeRecordsEmptyMessage)
                    )
                } else {
                    VStack(spacing: GlassTheme.Spacing.sm) {
                        ForEach(model.recentAnalyses) { analysis in
                            NavigationLink {
                                IPAAnalysisDetailView(analysis: analysis)
                            } label: {
                                HStack(alignment: .firstTextBaseline, spacing: GlassTheme.Spacing.sm) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(analysis.fileName)
                                            .font(.subheadline)
                                            .lineLimit(1)
                                            .foregroundStyle(GlassTheme.Palette.textPrimary)
                                        Text(analysis.analyzedAt.formatted(date: .abbreviated, time: .shortened))
                                            .font(.caption)
                                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                                    }
                                    Spacer(minLength: GlassTheme.Spacing.sm)
                                    StatusPill(
                                        text: analysis.status.localizedTitle.value(for: settings.language),
                                        tone: analysis.status.pillTone
                                    )
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            if analysis.id != model.recentAnalyses.last?.id {
                                DividerLine()
                            }
                        }
                    }
                }
            }
        }
    }

    private var riskSection: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            SectionHeader(title: l10n.t(.homeRiskSection))
            GlassCard {
                VStack(spacing: GlassTheme.Spacing.sm) {
                    ForEach(model.riskHighlights) { item in
                        NavigationLink {
                            RiskDetailView(item: item)
                        } label: {
                            HStack(alignment: .top, spacing: GlassTheme.Spacing.sm) {
                                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                                    Text(item.title.value(for: settings.language))
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(GlassTheme.Palette.textPrimary)
                                    Text(item.whatItIs.value(for: settings.language))
                                        .font(.caption)
                                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                                        .lineLimit(2)
                                        .multilineTextAlignment(.leading)
                                }
                                Spacer(minLength: GlassTheme.Spacing.xs)
                                StatusPill(
                                    text: item.level.localizedTitle.value(for: settings.language),
                                    tone: item.level.pillTone
                                )
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if item.id != model.riskHighlights.last?.id {
                            DividerLine()
                        }
                    }

                    DividerLine()

                    NavigationLink {
                        RiskLibraryView()
                    } label: {
                        HStack {
                            Text(l10n.t(.commonViewAll))
                                .font(.subheadline)
                                .foregroundStyle(GlassTheme.Palette.accent)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(GlassTheme.Palette.textTertiary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            Text(l10n.t(.homeRiskFootnote))
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var quickSection: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            SectionHeader(title: l10n.t(.homeQuickSection))
            GlassCard {
                VStack(spacing: GlassTheme.Spacing.sm) {
                    QuickLinkRow(symbolName: "paintbrush.pointed", title: l10n.t(.homeQuickBeauty)) {
                        container.router.open(.beauty)
                    }
                    DividerLine()
                    QuickLinkRow(symbolName: "puzzlepiece.extension", title: l10n.t(.homeQuickPlugins)) {
                        container.router.open(.plugins)
                    }
                    DividerLine()
                    QuickLinkRow(symbolName: "signature", title: l10n.t(.homeQuickSigning)) {
                        container.router.open(.signing)
                    }
                }
            }
        }
    }
}

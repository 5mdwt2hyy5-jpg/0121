import SwiftUI

struct ProfileView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        SigningView(embedsInNavigationStack: false)
                    } label: {
                        Label(l10n.t(.tabSigning), systemImage: "signature")
                    }

                    NavigationLink {
                        CertificatesView()
                    } label: {
                        HStack {
                            Label(l10n.t(.profileCertificates), systemImage: "checkmark.seal")
                            Spacer()
                            Text("\(container.certificateVault.records.count)")
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                    }
                } header: {
                    Text(l10n.t(.profileSigningSection))
                } footer: {
                    Text(l10n.t(.profileSigningNote))
                }

                Section {
                    NavigationLink {
                        IPARecordsView()
                    } label: {
                        HStack {
                            Label(l10n.t(.profileIPARecords), systemImage: "doc.zipper")
                            Spacer()
                            Text("\(container.analysisStore.analyses.count)")
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                    }
                    NavigationLink {
                        ThemeRecordsView()
                    } label: {
                        Label(LocalizedText(zhHans: "主题制作记录", en: "Theme records").value(for: language), systemImage: "paintpalette")
                    }
                    NavigationLink {
                        DetectionReportsView()
                    } label: {
                        HStack {
                            Label(l10n.t(.profileDetectionReports), systemImage: "checkmark.shield")
                            Spacer()
                            Text("\(container.detectionStore.reports.count)")
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                    }
                    NavigationLink {
                        ActivityLogView()
                    } label: {
                        Label(l10n.t(.profileActivity), systemImage: "clock.arrow.circlepath")
                    }
                    NavigationLink {
                        LocalDataView()
                    } label: {
                        Label(l10n.t(.profileDataFiles), systemImage: "folder")
                    }
                    NavigationLink {
                        BackupView()
                    } label: {
                        Label(l10n.t(.profileBackup), systemImage: "externaldrive")
                    }
                } header: {
                    Text(l10n.t(.profileRecordsSection))
                }

                Section {
                    Picker(selection: appearanceBinding) {
                        ForEach(AppAppearance.allCases) { appearance in
                            Text(appearance.localizedTitle.value(for: language)).tag(appearance)
                        }
                    } label: {
                        Text(l10n.t(.profileAppearance))
                    }

                    NavigationLink {
                        SponsorView()
                    } label: {
                        Label(l10n.t(.profileSponsor), systemImage: "heart")
                    }

                    NavigationLink {
                        VersionHistoryView()
                    } label: {
                        Label(l10n.t(.profileVersionHistory), systemImage: "clock.arrow.circlepath")
                    }

                    NavigationLink {
                        AboutView()
                    } label: {
                        Label(l10n.t(.profileAbout), systemImage: "info.circle")
                    }

                    InfoRow(label: l10n.t(.profileAboutVersion), value: appVersion)
                } header: {
                    Text(l10n.t(.profileMoreSection))
                }

                Section {
                    Text(l10n.t(.profileLocalOnlyNote))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(ScreenBackground())
            .navigationTitle(l10n.t(.profileTitle))
        }
    }

    private var appVersion: String {
        let version = container.bundle.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
        let build = container.bundle.infoDictionary?["CFBundleVersion"] as? String ?? "—"
        return "\(version) (\(build))"
    }

    private var appearanceBinding: Binding<AppAppearance> {
        Binding(
            get: { settings.appearance },
            set: { newValue in
                settings.setAppearance(newValue)
                container.auditLog.record(.settingsChanged, subject: l10n.t(.profileAppearance))
            }
        )
    }
}

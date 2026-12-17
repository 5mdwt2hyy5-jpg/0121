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

struct AboutView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }

    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var privacyText: String {
        t("Beautify 只在本机处理你手动导入的 IPA、主题和图片素材。它不会上传文件、不会解密 IPA、不会下载第三方 IPA，也不会自动注入或修改 App Store 安装的客户端。导出的文件是未签名 IPA，签名与安装由你在外部工具完成。资源修改范围仅限导入 IPA 内可识别的散装文件；Assets.car、客户端代码和未验证的客户端加载路径不在当前能力内。",
          "Beautify processes only the IPA, themes and image assets you import locally. It does not upload files, decrypt IPAs, download third-party IPAs, or inject into or modify App Store clients. Exported files are unsigned IPAs; signing and installation are done externally. Resource changes are limited to recognizable loose files in the imported IPA; Assets.car, client code and unverified client loading paths are outside the current scope.")
    }

    var body: some View {
        List {
            Section {
                VStack(spacing: 10) {
                    Image(systemName: "paintpalette.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.white)
                        .frame(width: 84, height: 84)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "#FF8AB9") ?? .pink, Color(hex: "#8A8CFF") ?? .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            in: RoundedRectangle(cornerRadius: 22, style: .continuous)
                        )
                        .shadow(color: Color.black.opacity(0.12), radius: 10, y: 5)
                    Text("Beautify")
                        .font(.title2.weight(.semibold))
                    Text(t("IPA 资源美化与未签名导出", "IPA resource beautification and unsigned export"))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .listRowBackground(Color.clear)
            }

            Section {
                NavigationLink {
                    VersionHistoryView()
                } label: {
                    Label(l10n.t(.profileVersionHistory), systemImage: "clock.arrow.circlepath")
                }
            } header: {
                Text(t("版本更新日志", "Version history"))
            }

            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text(t("隐私与安全", "Privacy & security"))
                        .font(.subheadline.weight(.semibold))
                    Text(privacyText)
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 6)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(l10n.t(.profileAbout))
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
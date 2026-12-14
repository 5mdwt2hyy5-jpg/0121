import SwiftUI
import UniformTypeIdentifiers

/// Certificate and provisioning-profile management. Files are parsed locally;
/// passwords and private keys are never requested or stored.
struct CertificatesView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    @State private var showImporter = false
    @State private var errorMessage: String?
    @State private var pendingDeletion: CertificateRecord?

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var contentTypes: [UTType] {
        ["cer", "crt", "der", "mobileprovision"].compactMap { UTType(filenameExtension: $0) }
    }

    var body: some View {
        List {
            Section {
                importCard
            } footer: {
                Text(t("只读取证书主体、Team ID 与有效期；不会读取或保存私钥。.p12 需要密码与钥匙串，当前不支持。",
                       "Only subject, Team ID and validity are read. Private keys are never read or stored. .p12 needs a password and keychain access, so it is not supported yet."))
            }

            if !container.certificateVault.records.isEmpty {
                Section {
                    ForEach(container.certificateVault.records) { record in
                        row(record)
                            .swipeActions {
                                Button(role: .destructive) {
                                    container.certificateVault.delete(record)
                                } label: {
                                    Label(t("删除", "Delete"), systemImage: "trash")
                                }
                            }
                    }
                } header: {
                    Text(t("已导入", "Imported"))
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("证书与描述文件", "Certificates & profiles"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showImporter = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel(t("导入", "Import"))
            }
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: contentTypes,
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                do {
                    _ = try container.certificateVault.importFile(at: url)
                } catch {
                    errorMessage = error.localizedDescription
                }
            case .failure(let error):
                errorMessage = error.localizedDescription
            }
        }
        .alert(t("导入失败", "Import failed"), isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button(t("好", "OK"), role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private var importCard: some View {
        HStack(spacing: 14) {
            Image(systemName: "checkmark.seal")
                .font(.system(size: 28))
                .foregroundStyle(GlassTheme.Palette.accent)
                .frame(width: 48, height: 48)
                .background(GlassTheme.Palette.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(t("导入证书或描述文件", "Import certificate or profile"))
                    .font(.headline)
                Text(".cer / .crt / .der / .mobileprovision")
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }
            Spacer()
            Button(t("导入", "Import")) { showImporter = true }
                .buttonStyle(.bordered)
        }
    }

    private func row(_ record: CertificateRecord) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: record.kind.symbolName)
                .font(.title3)
                .foregroundStyle(GlassTheme.Palette.accent)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 3) {
                Text(record.fileName)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                Text(record.subject)
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                    .lineLimit(2)
                HStack(spacing: 8) {
                    Text(record.kind.localizedTitle.value(for: language))
                    if let team = record.teamID {
                        Text("Team \(team)")
                    }
                    if let expiry = record.notAfter {
                        Text(expiry.formatted(date: .abbreviated, time: .omitted))
                    }
                }
                .font(.caption2)
                .foregroundStyle(GlassTheme.Palette.textTertiary)
            }

            Spacer(minLength: 0)

            StatusPill(
                text: record.isExpired
                    ? t("已过期", "Expired")
                    : t("有效", "Valid"),
                tone: record.isExpired ? .danger : .success
            )
        }
        .padding(.vertical, 2)
    }
}

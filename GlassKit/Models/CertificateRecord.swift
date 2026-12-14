import Foundation
import Observation
import CryptoKit
import UIKit

enum CertificateKind: String, Codable, CaseIterable, Identifiable, Hashable {
    case certificate
    case profile

    var id: String { rawValue }

    var localizedTitle: LocalizedText {
        switch self {
        case .certificate: LocalizedText(zhHans: "证书", en: "Certificate")
        case .profile: LocalizedText(zhHans: "描述文件", en: "Provisioning profile")
        }
    }

    var symbolName: String {
        switch self {
        case .certificate: "checkmark.seal"
        case .profile: "doc.text.below.ecg"
        }
    }
}

/// Metadata parsed from a certificate or provisioning profile. The original
/// file is stored locally; passwords and private keys are never requested.
struct CertificateRecord: Identifiable, Codable, Hashable {
    let id: UUID
    let kind: CertificateKind
    let fileName: String
    let storedFileName: String
    let sha256: String
    let importedAt: Date
    let subject: String
    let teamID: String?
    let notBefore: Date?
    let notAfter: Date?
    let deviceCount: Int?

    var isExpired: Bool {
        guard let notAfter else { return false }
        return notAfter < Date()
    }
}

@MainActor
@Observable
final class CertificateVault {
    private(set) var records: [CertificateRecord] = []
    private(set) var lastError: AppError?

    private let store: DataStore
    private let directory: URL
    private let fileManager: FileManager

    init(store: DataStore, directory: URL, fileManager: FileManager = .default) {
        self.store = store
        self.directory = directory
        self.fileManager = fileManager
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        reload()
    }

    static func defaultDirectory(fileManager: FileManager = .default) throws -> URL {
        guard let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            throw AppError.storageUnavailable("Application Support directory not found")
        }
        return base
            .appendingPathComponent("GlassKit", isDirectory: true)
            .appendingPathComponent("Certificates", isDirectory: true)
    }

    func importFile(at url: URL) throws -> CertificateRecord {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer { if didAccess { url.stopAccessingSecurityScopedResource() } }

        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            throw AppError.fileAccessDenied(error.localizedDescription)
        }
        return try importData(data, fileName: url.lastPathComponent)
    }

    func importData(_ data: Data, fileName: String) throws -> CertificateRecord {
        guard data.count <= 8 * 1024 * 1024 else {
            throw AppError.unsupportedOperation("文件超过 8 MB")
        }

        let ext = (fileName as NSString).pathExtension.lowercased()
        let kind: CertificateKind
        let subject: String
        let teamID: String?
        let notBefore: Date?
        let notAfter: Date?
        let deviceCount: Int?

        switch ext {
        case "mobileprovision":
            guard let content = ProvisioningProfileParser.parse(data: data) else {
                throw AppError.unsupportedOperation("描述文件无法解析")
            }
            let summary = content.summary
            kind = .profile
            subject = summary.name ?? fileName
            teamID = summary.teamIdentifier
            notBefore = nil
            notAfter = summary.expirationDate
            deviceCount = summary.provisionedDeviceCount
        case "cer", "crt", "der":
            guard let summary = CertificateParser.summary(der: data, index: 0) else {
                throw AppError.unsupportedOperation("证书无法解析")
            }
            kind = .certificate
            subject = summary.subject
            teamID = nil
            notBefore = summary.notBefore
            notAfter = summary.notAfter
            deviceCount = nil
        default:
            throw AppError.unsupportedOperation("仅支持 .cer / .crt / .der / .mobileprovision")
        }

        let storedName = "\(UUID().uuidString).\(ext)"
        let destination = directory.appendingPathComponent(storedName, isDirectory: false)
        do {
            try data.write(to: destination, options: .atomic)
        } catch {
            throw AppError.storageUnavailable(error.localizedDescription)
        }

        let record = CertificateRecord(
            id: UUID(),
            kind: kind,
            fileName: fileName,
            storedFileName: storedName,
            sha256: SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined(),
            importedAt: Date(),
            subject: subject,
            teamID: teamID,
            notBefore: notBefore,
            notAfter: notAfter,
            deviceCount: deviceCount
        )

        var copy = records
        copy.insert(record, at: 0)
        do {
            try store.save(copy, to: .certificates)
            records = copy
            lastError = nil
            return record
        } catch {
            try? fileManager.removeItem(at: destination)
            throw error
        }
    }

    func delete(_ record: CertificateRecord) {
        try? fileManager.removeItem(at: fileURL(for: record))
        var copy = records
        copy.removeAll { $0.id == record.id }
        do {
            try store.save(copy, to: .certificates)
            records = copy
            lastError = nil
        } catch let error as AppError {
            lastError = error
        } catch {
            lastError = .encodingFailed(error.localizedDescription)
        }
    }

    func fileURL(for record: CertificateRecord) -> URL {
        directory.appendingPathComponent(record.storedFileName, isDirectory: false)
    }

    func reload() {
        do {
            records = try store.load([CertificateRecord].self, from: .certificates) ?? []
            lastError = nil
        } catch {
            lastError = .decodingFailed(error.localizedDescription)
        }
    }
}

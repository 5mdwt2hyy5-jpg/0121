import Foundation

/// Names of the JSON documents GlassKit owns. Keeping them in one enum makes
/// file based backup, inspection and deletion straightforward.
enum StorageKey: String, CaseIterable, Identifiable {
    case settings = "settings"
    case beautySchemes = "beauty-schemes"
    case plugins = "plugins"
    case auditEvents = "audit-events"
    case beautyAssets = "beauty-assets"
    case ipaAnalyses = "ipa-analyses"
    case pluginIndex = "plugin-index"
    case clientVerifications = "client-verifications"
    case certificates = "certificates"
    case detectionReports = "detection-reports"
    case ipaProcessRecords = "ipa-process-records"

    var id: String { rawValue }
    var fileName: String { "\(rawValue).json" }

    var displayTitle: LocalizedText {
        switch self {
        case .settings: LocalizedText(zhHans: "设置", en: "Settings")
        case .beautySchemes: LocalizedText(zhHans: "美化方案", en: "Beauty presets")
        case .plugins: LocalizedText(zhHans: "插件清单", en: "Plugin manifests")
        case .auditEvents: LocalizedText(zhHans: "操作历史", en: "Activity history")
        case .beautyAssets: LocalizedText(zhHans: "素材索引", en: "Asset index")
        case .ipaAnalyses: LocalizedText(zhHans: "IPA 分析记录", en: "IPA analyses")
        case .pluginIndex: LocalizedText(zhHans: "插件更新索引", en: "Plugin update index")
        case .clientVerifications: LocalizedText(zhHans: "客户端验证记录", en: "Client verifications")
        case .certificates: LocalizedText(zhHans: "证书与描述文件", en: "Certificates & profiles")
        case .detectionReports: LocalizedText(zhHans: "主题检测报告", en: "Theme detection reports")
        case .ipaProcessRecords: LocalizedText(zhHans: "IPA 处理记录", en: "IPA processing records")
        }
    }
}

struct StoredFileInfo: Identifiable, Hashable {
    let key: StorageKey
    let size: Int64

    var id: String { key.rawValue }
}

/// Local persistence abstraction. Implementations must be synchronous and
/// safe to call from the main actor; documents are small JSON files.
protocol DataStore: AnyObject {
    func load<T: Decodable>(_ type: T.Type, from key: StorageKey) throws -> T?
    func save<T: Encodable>(_ value: T, to key: StorageKey) throws
    func delete(_ key: StorageKey) throws
    func fileInfos() -> [StoredFileInfo]
    var locationDescription: String { get }
}

/// Shared JSON coding for the app's own documents. Dates are stored as the raw
/// reference interval so a round-trip is bit exact, which keeps `Equatable`
/// models comparable after reload.
enum StoreCoding {
    static func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .custom { date, encoder in
            var container = encoder.singleValueContainer()
            try container.encode(date.timeIntervalSinceReferenceDate)
        }
        return encoder
    }

    static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let interval = try container.decode(Double.self)
            return Date(timeIntervalSinceReferenceDate: interval)
        }
        return decoder
    }
}

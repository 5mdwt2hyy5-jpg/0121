import Foundation

struct PluginDependency: Codable, Hashable, Identifiable {
    var id: String
    var minimumVersion: String

    init(id: String, minimumVersion: String) {
        self.id = id
        self.minimumVersion = minimumVersion
    }
}

struct PluginIntegrity: Codable, Hashable {
    var algorithm: String
    var digest: String

    init(algorithm: String = "", digest: String = "") {
        self.algorithm = algorithm
        self.digest = digest
    }

    var isDeclared: Bool {
        !digest.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

/// Declarative description of a plugin. GlassKit only stores and analyses the
/// manifest; it never executes or injects plugin code.
struct PluginManifest: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var version: String
    var author: String
    var source: String
    var minimumIOSVersion: String
    var supportedWeChatVersions: [String]
    var supportedQQVersions: [String]
    var supportedDouyinVersions: [String]
    var dependencies: [PluginDependency]
    var requiredEntitlements: [String]
    var requiredAppGroups: [String]
    var riskLevel: RiskLevel
    var integrity: PluginIntegrity
    var conflictsWith: [String]
    var capabilities: [String]
    var installNotes: String
    var uninstallNotes: String

    init(
        id: String,
        name: String,
        version: String,
        author: String,
        source: String,
        minimumIOSVersion: String,
        supportedWeChatVersions: [String] = [],
        supportedQQVersions: [String] = [],
        supportedDouyinVersions: [String] = [],
        dependencies: [PluginDependency] = [],
        requiredEntitlements: [String] = [],
        requiredAppGroups: [String] = [],
        riskLevel: RiskLevel = .medium,
        integrity: PluginIntegrity = PluginIntegrity(),
        conflictsWith: [String] = [],
        capabilities: [String] = [],
        installNotes: String = "",
        uninstallNotes: String = ""
    ) {
        self.id = id
        self.name = name
        self.version = version
        self.author = author
        self.source = source
        self.minimumIOSVersion = minimumIOSVersion
        self.supportedWeChatVersions = supportedWeChatVersions
        self.supportedQQVersions = supportedQQVersions
        self.supportedDouyinVersions = supportedDouyinVersions
        self.dependencies = dependencies
        self.requiredEntitlements = requiredEntitlements
        self.requiredAppGroups = requiredAppGroups
        self.riskLevel = riskLevel
        self.integrity = integrity
        self.conflictsWith = conflictsWith
        self.capabilities = capabilities
        self.installNotes = installNotes
        self.uninstallNotes = uninstallNotes
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        version = try container.decode(String.self, forKey: .version)
        author = try container.decodeIfPresent(String.self, forKey: .author) ?? ""
        source = try container.decodeIfPresent(String.self, forKey: .source) ?? ""
        minimumIOSVersion = try container.decodeIfPresent(String.self, forKey: .minimumIOSVersion) ?? ""
        supportedWeChatVersions = try container.decodeIfPresent([String].self, forKey: .supportedWeChatVersions) ?? []
        supportedQQVersions = try container.decodeIfPresent([String].self, forKey: .supportedQQVersions) ?? []
        supportedDouyinVersions = try container.decodeIfPresent([String].self, forKey: .supportedDouyinVersions) ?? []
        dependencies = try container.decodeIfPresent([PluginDependency].self, forKey: .dependencies) ?? []
        requiredEntitlements = try container.decodeIfPresent([String].self, forKey: .requiredEntitlements) ?? []
        requiredAppGroups = try container.decodeIfPresent([String].self, forKey: .requiredAppGroups) ?? []
        riskLevel = try container.decodeIfPresent(RiskLevel.self, forKey: .riskLevel) ?? .medium
        integrity = try container.decodeIfPresent(PluginIntegrity.self, forKey: .integrity) ?? PluginIntegrity()
        conflictsWith = try container.decodeIfPresent([String].self, forKey: .conflictsWith) ?? []
        capabilities = try container.decodeIfPresent([String].self, forKey: .capabilities) ?? []
        installNotes = try container.decodeIfPresent(String.self, forKey: .installNotes) ?? ""
        uninstallNotes = try container.decodeIfPresent(String.self, forKey: .uninstallNotes) ?? ""
    }

    /// Structural validation performed on import. It rejects unusable
    /// manifests instead of silently storing partial data.
    func validated() throws -> PluginManifest {
        let trimmedID = id.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedID.isEmpty else { throw AppError.invalidPluginManifest("missing id") }
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AppError.invalidPluginManifest("missing name")
        }
        guard SemanticVersion(version) != nil else {
            throw AppError.invalidPluginManifest("invalid version '\(version)'")
        }
        guard SemanticVersion(minimumIOSVersion) != nil else {
            throw AppError.invalidPluginManifest("invalid minimumIOSVersion '\(minimumIOSVersion)'")
        }
        for dependency in dependencies {
            guard !dependency.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  SemanticVersion(dependency.minimumVersion) != nil else {
                throw AppError.invalidPluginManifest("invalid dependency '\(dependency.id)'")
            }
        }
        guard !conflictsWith.contains(trimmedID) else {
            throw AppError.invalidPluginManifest("plugin conflicts with itself")
        }

        var copy = self
        copy.id = trimmedID
        return copy
    }

    func supportedVersions(for channel: SocialChannel) -> [String] {
        switch channel {
        case .wechat: supportedWeChatVersions
        case .qq: supportedQQVersions
        case .douyin: supportedDouyinVersions
        case .custom: []
        }
    }
}

/// A manifest plus its local bookkeeping. The manifest itself is never
/// rewritten by GlassKit.
struct PluginRecord: Identifiable, Codable, Hashable {
    var manifest: PluginManifest
    var importedAt: Date
    var sourceFileName: String
    var packageFileName: String?
    var computedDigest: String?
    var payloadFiles: [String]
    var integrityVerified: Bool?

    var id: String { manifest.id }

    init(
        manifest: PluginManifest,
        importedAt: Date = Date(),
        sourceFileName: String,
        packageFileName: String? = nil,
        computedDigest: String? = nil,
        payloadFiles: [String] = [],
        integrityVerified: Bool? = nil
    ) {
        self.manifest = manifest
        self.importedAt = importedAt
        self.sourceFileName = sourceFileName
        self.packageFileName = packageFileName
        self.computedDigest = computedDigest
        self.payloadFiles = payloadFiles
        self.integrityVerified = integrityVerified
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        manifest = try container.decode(PluginManifest.self, forKey: .manifest)
        importedAt = try container.decode(Date.self, forKey: .importedAt)
        sourceFileName = try container.decode(String.self, forKey: .sourceFileName)
        packageFileName = try container.decodeIfPresent(String.self, forKey: .packageFileName)
        computedDigest = try container.decodeIfPresent(String.self, forKey: .computedDigest)
        payloadFiles = try container.decodeIfPresent([String].self, forKey: .payloadFiles) ?? []
        integrityVerified = try container.decodeIfPresent(Bool.self, forKey: .integrityVerified)
    }

    var hasPackage: Bool {
        packageFileName != nil
    }
}

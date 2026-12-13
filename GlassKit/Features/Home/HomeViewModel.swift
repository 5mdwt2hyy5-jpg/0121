import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {
    private let deviceInfoProvider: DeviceInfoProvider
    private let installedAppDetector: InstalledAppDetector
    private let signingInspector: SigningEnvironmentInspector
    private let pluginLibrary: PluginLibrary
    private let beautyStore: BeautySchemeStore
    private let compatibilityEngine: CompatibilityEngine
    private let analysisStore: AnalysisStore

    private(set) var device: DeviceProfile?
    private(set) var presence: [SocialChannel: SocialAppPresence] = [:]
    private(set) var signing: SigningEnvironmentSummary?
    private(set) var compatibilityStatus: CompatibilityStatus = .notEvaluated
    private(set) var lastRefreshed: Date?

    init(
        deviceInfoProvider: DeviceInfoProvider,
        installedAppDetector: InstalledAppDetector,
        signingInspector: SigningEnvironmentInspector,
        pluginLibrary: PluginLibrary,
        beautyStore: BeautySchemeStore,
        compatibilityEngine: CompatibilityEngine,
        analysisStore: AnalysisStore
    ) {
        self.deviceInfoProvider = deviceInfoProvider
        self.installedAppDetector = installedAppDetector
        self.signingInspector = signingInspector
        self.pluginLibrary = pluginLibrary
        self.beautyStore = beautyStore
        self.compatibilityEngine = compatibilityEngine
        self.analysisStore = analysisStore
    }

    var pluginCount: Int { pluginLibrary.records.count }
    var schemeCount: Int { beautyStore.schemes.count }
    var recentAnalyses: [IPAAnalysis] { analysisStore.analyses }

    var riskHighlights: [RiskItem] { RiskCatalog.highlights }

    func refresh() {
        let profile = deviceInfoProvider.current()
        device = profile
        presence = [
            .wechat: installedAppDetector.presence(of: .wechat),
            .qq: installedAppDetector.presence(of: .qq),
            .douyin: installedAppDetector.presence(of: .douyin)
        ]
        signing = signingInspector.inspect()
        compatibilityStatus = evaluateCompatibility(systemVersion: profile.systemVersion)
        lastRefreshed = Date()
    }

    func presence(for channel: SocialChannel) -> SocialAppPresence? {
        presence[channel]
    }

    /// The client version is deliberately `nil`: iOS does not expose it. The
    /// engine therefore reports a warning instead of a fake green status.
    private func evaluateCompatibility(systemVersion: String) -> CompatibilityStatus {
        let manifests = pluginLibrary.manifests
        guard !manifests.isEmpty else { return .notEvaluated }
        guard let version = SemanticVersion(systemVersion) else { return .notEvaluated }

        let results = manifests.map { manifest in
            compatibilityEngine.evaluateAll(
                manifest: manifest,
                systemVersion: version,
                installedPlugins: manifests,
                clientVersion: nil
            )
        }
        return results.reduce(CompatibilityStatus.compatible) { partial, result in
            result.status.rank > partial.rank ? result.status : partial
        }
    }
}

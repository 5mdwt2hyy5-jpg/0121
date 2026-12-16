import Foundation
import Observation

/// Dependency container. Everything is created once per launch and injected
/// through the SwiftUI environment, which keeps views free of singletons.
@MainActor
@Observable
final class AppContainer {
    let dataStore: DataStore
    let bundle: Bundle

    let settings: AppSettings
    let auditLog: AuditLogStore
    let beautyStore: BeautySchemeStore
    let pluginLibrary: PluginLibrary
    let pluginIndexStore: PluginIndexStore
    let assetLibrary: AssetLibrary
    let schemeDocumentService: BeautySchemeDocumentService
    let analysisStore: AnalysisStore
    let detectionStore: DetectionReportStore
    let themeDetectionEngine: ThemeDetectionEngine
    let ipaAnalysisService: IPAAnalysisService
    let ipaProcessingService: IPAProcessingService
    let ipaProcessRecordStore: IPAProcessRecordStore
    let verificationStore: VerificationStore
    let certificateVault: CertificateVault
    let environmentProbe: RuntimeEnvironmentProbe
    let adaptationEngine: AdaptationEngine
    let router: AppRouter

    let deviceInfoProvider: DeviceInfoProvider
    let installedAppDetector: InstalledAppDetector
    let signingInspector: SigningEnvironmentInspector
    let compatibilityEngine: CompatibilityEngine

    let homeModel: HomeViewModel
    let beautyModel: BeautyViewModel
    let pluginsModel: PluginsViewModel
    let backupService: BackupService

    init(dataStore: DataStore, bundle: Bundle = .main) {
        self.dataStore = dataStore
        self.bundle = bundle

        let settings = AppSettings(store: dataStore)
        // The in-app language picker was removed in the second design pass;
        // follow the system language instead of being stuck on an old choice.
        if settings.language != .system {
            settings.setLanguage(.system)
        }
        let auditLog = AuditLogStore(store: dataStore)
        let beautyStore = BeautySchemeStore(store: dataStore)
        let pluginLibrary = PluginLibrary(store: dataStore, packageDirectory: AssetLibrary.defaultPackageDirectory())
        let pluginIndexStore = PluginIndexStore(store: dataStore)
        let assetDirectory = (try? AssetLibrary.defaultDirectory())
            ?? FileManager.default.temporaryDirectory.appendingPathComponent("GlassKitAssets", isDirectory: true)
        let assetLibrary = AssetLibrary(store: dataStore, directory: assetDirectory)
        let schemeDocumentService = BeautySchemeDocumentService()
        let analysisStore = AnalysisStore(store: dataStore)
        let detectionStore = DetectionReportStore(store: dataStore)
        let themeDetectionEngine = ThemeDetectionEngine()
        let ipaDirectory = (try? IPAAnalysisService.defaultDirectory())
            ?? FileManager.default.temporaryDirectory.appendingPathComponent("GlassKitIPAs", isDirectory: true)
        let ipaAnalysisService = IPAAnalysisService(directory: ipaDirectory)
        let processedDirectory = (try? IPAProcessingService.defaultDirectory())
            ?? FileManager.default.temporaryDirectory.appendingPathComponent("GlassKitProcessed", isDirectory: true)
        let ipaProcessingService = IPAProcessingService(outputDirectory: processedDirectory)
        let ipaProcessRecordStore = IPAProcessRecordStore(store: dataStore)
        let verificationStore = VerificationStore(store: dataStore)
        let certificateDirectory = (try? CertificateVault.defaultDirectory())
            ?? FileManager.default.temporaryDirectory.appendingPathComponent("GlassKitCertificates", isDirectory: true)
        let certificateVault = CertificateVault(store: dataStore, directory: certificateDirectory)
        let environmentProbe = RuntimeEnvironmentProbe()
        let adaptationEngine = AdaptationEngine()
        let router = AppRouter()
        let deviceInfoProvider = DeviceInfoProvider()
        let installedAppDetector = InstalledAppDetector()
        let signingInspector = SigningEnvironmentInspector(bundle: bundle)
        let compatibilityEngine = CompatibilityEngine()

        self.settings = settings
        self.auditLog = auditLog
        self.beautyStore = beautyStore
        self.pluginLibrary = pluginLibrary
        self.pluginIndexStore = pluginIndexStore
        self.assetLibrary = assetLibrary
        self.schemeDocumentService = schemeDocumentService
        self.analysisStore = analysisStore
        self.detectionStore = detectionStore
        self.themeDetectionEngine = themeDetectionEngine
        self.ipaAnalysisService = ipaAnalysisService
        self.ipaProcessingService = ipaProcessingService
        self.ipaProcessRecordStore = ipaProcessRecordStore
        self.verificationStore = verificationStore
        self.certificateVault = certificateVault
        self.environmentProbe = environmentProbe
        self.adaptationEngine = adaptationEngine
        self.router = router
        self.deviceInfoProvider = deviceInfoProvider
        self.installedAppDetector = installedAppDetector
        self.signingInspector = signingInspector
        self.compatibilityEngine = compatibilityEngine

        self.homeModel = HomeViewModel(
            deviceInfoProvider: deviceInfoProvider,
            installedAppDetector: installedAppDetector,
            signingInspector: signingInspector,
            pluginLibrary: pluginLibrary,
            beautyStore: beautyStore,
            compatibilityEngine: compatibilityEngine,
            analysisStore: analysisStore
        )
        self.beautyModel = BeautyViewModel(store: beautyStore, auditLog: auditLog)
        self.pluginsModel = PluginsViewModel(
            library: pluginLibrary,
            engine: compatibilityEngine,
            auditLog: auditLog,
            deviceInfoProvider: deviceInfoProvider,
            indexStore: pluginIndexStore
        )
        self.backupService = BackupService(
            settings: settings,
            schemes: beautyStore,
            plugins: pluginLibrary,
            auditLog: auditLog,
            bundle: bundle
        )
    }

    static func live() -> AppContainer {
        do {
            let store = try JSONFileStore.applicationSupport()
            AppLog.info("storage ready at \(store.locationDescription)", category: "storage")
            return AppContainer(dataStore: store)
        } catch {
            AppLog.error("falling back to in-memory storage: \(error.localizedDescription)", category: "storage")
            return AppContainer(dataStore: InMemoryDataStore())
        }
    }

    static let preview = AppContainer(dataStore: InMemoryDataStore())

    func reloadAll() {
        settings.reload()
        beautyStore.reload()
        pluginLibrary.reload()
        pluginIndexStore.reload()
        assetLibrary.reload()
        analysisStore.reload()
        detectionStore.reload()
        verificationStore.reload()
        certificateVault.reload()
        auditLog.reload()
        homeModel.refresh()
    }

    func deleteDataFile(_ key: StorageKey) throws {
        if key == .beautyAssets {
            assetLibrary.deleteAllFiles()
        } else {
            try dataStore.delete(key)
        }
        reloadAll()
    }

    func deleteAllData() throws {
        for key in StorageKey.allCases {
            try dataStore.delete(key)
        }
        reloadAll()
    }
}

import XCTest
@testable import GlassKit

@MainActor
final class SettingsTests: XCTestCase {
    func testDefaultsFollowSystem() {
        let settings = AppSettings(store: InMemoryDataStore())
        XCTAssertEqual(settings.language, .system)
        XCTAssertEqual(settings.appearance, .system)
    }

    func testLanguageChangePersists() {
        let dataStore = InMemoryDataStore()
        let settings = AppSettings(store: dataStore)

        settings.setLanguage(.english)

        XCTAssertEqual(settings.language, .english)
        let reloaded = AppSettings(store: dataStore)
        XCTAssertEqual(reloaded.language, .english)
    }

    func testAppearanceChangePersists() {
        let dataStore = InMemoryDataStore()
        let settings = AppSettings(store: dataStore)

        settings.setAppearance(.dark)

        XCTAssertEqual(AppSettings(store: dataStore).appearance, .dark)
    }

    func testLocalisationFollowsSetting() {
        let settings = AppSettings(store: InMemoryDataStore())
        settings.setLanguage(.english)
        XCTAssertEqual(settings.l10n.t(.tabHome), "Home")

        settings.setLanguage(.simplifiedChinese)
        XCTAssertEqual(settings.l10n.t(.tabHome), "首页")
    }
}

@MainActor
final class AuditLogTests: XCTestCase {
    func testRecordsNewestFirst() {
        let audit = AuditLogStore(store: InMemoryDataStore())

        audit.record(.schemeCreated, subject: "A")
        audit.record(.schemeUpdated, subject: "B")

        XCTAssertEqual(audit.events.map(\.subject), ["B", "A"])
    }

    func testRiskEventsOnlyIncludeRiskyOperations() {
        let audit = AuditLogStore(store: InMemoryDataStore())

        audit.record(.schemeCreated, subject: "A")
        audit.record(.pluginImported, subject: "Plugin")

        XCTAssertEqual(audit.events.count, 2)
        XCTAssertEqual(audit.riskEvents.count, 1)
        XCTAssertEqual(audit.riskEvents.first?.riskLevel, .medium)
    }

    func testEventsPersistAcrossInstances() {
        let dataStore = InMemoryDataStore()
        let audit = AuditLogStore(store: dataStore)
        audit.record(.backupExported, subject: "backup.json")

        let reloaded = AuditLogStore(store: dataStore)
        XCTAssertEqual(reloaded.events.count, 1)
        XCTAssertEqual(reloaded.events.first?.kind, .backupExported)
    }
}

@MainActor
final class BackupServiceTests: XCTestCase {
    func testBackupContainsLocalRecords() throws {
        let dataStore = InMemoryDataStore()
        let settings = AppSettings(store: dataStore)
        let schemes = BeautySchemeStore(store: dataStore)
        let plugins = PluginLibrary(store: dataStore)
        let audit = AuditLogStore(store: dataStore)

        settings.setLanguage(.english)
        _ = try schemes.create(BeautyScheme(name: "Backup preset", channel: .qq))
        audit.record(.schemeCreated, subject: "Backup preset")

        let service = BackupService(
            settings: settings,
            schemes: schemes,
            plugins: plugins,
            auditLog: audit,
            bundle: .main
        )

        let url = try service.writeBackup()
        defer { try? FileManager.default.removeItem(at: url) }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let payload = try decoder.decode(BackupPayload.self, from: Data(contentsOf: url))

        XCTAssertEqual(payload.formatVersion, BackupPayload.currentFormatVersion)
        XCTAssertEqual(payload.settings.language, .english)
        XCTAssertEqual(payload.schemes.count, 1)
        XCTAssertEqual(payload.auditEvents.count, 1)
        XCTAssertFalse(payload.appVersion.isEmpty)
    }
}

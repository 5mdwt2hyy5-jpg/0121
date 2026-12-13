import XCTest
@testable import GlassKit

final class L10nTests: XCTestCase {
    func testEveryKeyHasBothTranslations() {
        for key in L10nKey.allCases {
            let zh = L10n.chinese[key]
            let en = L10n.english[key]

            XCTAssertNotNil(zh, "missing zh-Hans translation for \(key.rawValue)")
            XCTAssertNotNil(en, "missing en translation for \(key.rawValue)")
            XCTAssertFalse((zh ?? "").isEmpty, "empty zh-Hans translation for \(key.rawValue)")
            XCTAssertFalse((en ?? "").isEmpty, "empty en translation for \(key.rawValue)")
            XCTAssertNotEqual(zh, key.rawValue, "zh-Hans falls back to the raw key for \(key.rawValue)")
        }
    }

    func testTablesContainExactlyTheKnownKeys() {
        XCTAssertEqual(Set(L10n.chinese.keys), Set(L10nKey.allCases))
        XCTAssertEqual(Set(L10n.english.keys), Set(L10nKey.allCases))
    }

    func testFormattingUsesLocalizedPlaceholder() {
        let chinese = L10n(language: .simplifiedChinese)
        let english = L10n(language: .english)

        XCTAssertEqual(chinese.format(.homeStatusPluginsValue, 3), "3 个")
        XCTAssertEqual(english.format(.homeStatusPluginsValue, 3), "3")
    }

    func testLocalizedTextSelectsLanguage() {
        let text = LocalizedText(zhHans: "微信", en: "WeChat")
        XCTAssertEqual(text.value(for: .simplifiedChinese), "微信")
        XCTAssertEqual(text.value(for: .english), "WeChat")
    }
}

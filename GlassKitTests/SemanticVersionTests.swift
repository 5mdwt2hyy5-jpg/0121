import XCTest
@testable import GlassKit

final class SemanticVersionTests: XCTestCase {
    func testParsesDottedNumbers() {
        XCTAssertEqual(SemanticVersion("17.0")?.components, [17, 0])
        XCTAssertEqual(SemanticVersion(" 8.0.50 ")?.components, [8, 0, 50])
        XCTAssertEqual(SemanticVersion("26")?.components, [26])
    }

    func testRejectsInvalidInput() {
        XCTAssertNil(SemanticVersion(""))
        XCTAssertNil(SemanticVersion("abc"))
        XCTAssertNil(SemanticVersion("1.x"))
        XCTAssertNil(SemanticVersion("1..2"))
    }

    func testComparisonPadsMissingComponents() {
        let short = SemanticVersion("17")!
        let long = SemanticVersion("17.0.1")!
        XCTAssertLessThan(short, long)
        XCTAssertEqual(short, SemanticVersion("17.0")!)
        XCTAssertFalse(short < SemanticVersion("17.0")!)
    }

    func testIsAtLeast() {
        let current = SemanticVersion("26.1")!
        XCTAssertTrue(current.isAtLeast(SemanticVersion("17.0")!))
        XCTAssertFalse(current.isAtLeast(SemanticVersion("27.0")!))
    }
}

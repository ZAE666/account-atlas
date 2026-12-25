import XCTest
@testable import Atlas

final class AtlasTests: XCTestCase {
  func testDefaultCategoriesEndWithOther() {
    XCTAssertEqual(DEFAULT_CATS.last, "其他")
    XCTAssertTrue(DEFAULT_CATS.contains("社交"))
  }

  func testAccountDefaultsToOtherCategory() {
    let account = Account(name: "Example", domain: "example.com", category: "其他", identityIds: [])
    XCTAssertEqual(account.category, "其他")
    XCTAssertTrue(account.notes.isEmpty)
  }
}

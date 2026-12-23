import XCTest
@testable import Chidon

final class ChidonTests: XCTestCase {
    func testStoreRequirements() {
        let info = Bundle.main.infoDictionary ?? [:]
        XCTAssertFalse((info["CFBundleDisplayName"] as? String ?? "").isEmpty)
        // אפל דוחה העלאה בלי ארבעת הכיוונים
        XCTAssertEqual((info["UISupportedInterfaceOrientations"] as? [String])?.count, 4)
    }

    func testBankLoads() {
        XCTAssertGreaterThan(Question.all.count, 250)
        for q in Question.all { XCTAssertEqual(Set([q.right] + q.wrong).count, 4, q.text) }
        XCTAssertNil(Question(line: "רק|שתיים"))
    }

    func testDuelRules() {
        var d = Duel(questions: Array(Question.all.prefix(3)), goal: 1, shuffle: false)
        let q = d.question!
        d.buzz(1)
        d.buzz(0) // מאוחר מדי
        XCTAssertEqual(d.phase, .answering(1))
        d.answer(q.wrong[0])
        XCTAssertEqual(d.phase, .answering(0))
        d.answer(q.right)
        XCTAssertEqual(d.scores, [1, 0])
        XCTAssertEqual(d.champion, 0)
    }
}

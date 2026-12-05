import XCTest

final class PracticeRoundTests: XCTestCase {
    func testKnownCardsAreUniqueAndSkipReview() {
        for size in [10, 20, 40, words.count].filter({ $0 <= words.count }) {
            var round = PracticeRound()
            round.start(size: size)
            var seen = Set<String>()
            for _ in 0..<size {
                XCTAssertEqual(round.phase, .round)
                XCTAssertTrue(seen.insert(round.current?.singular.spanish ?? "").inserted)
                round.swipe(.right)
            }
            XCTAssertEqual(round.phase, .done)
            XCTAssertEqual(round.knownCount, size)
            XCTAssertNil(round.current)
        }
    }

    func testEachRetryContainsOnlyTheLastMisses() throws {
        var round = PracticeRound()
        round.start(size: 3)
        var missed = Set<String>()
        for direction in [Swipe.left, .right, .left] {
            let word = try XCTUnwrap(round.current)
            if direction == .left { missed.insert(word.singular.spanish) }
            round.swipe(direction)
        }
        round.swipe(.right)
        round.swipe(.right)
        round.repeatMissed()
        XCTAssertEqual(round.total, 2)
        let first = try XCTUnwrap(round.current)
        round.swipe(.right)
        let second = try XCTUnwrap(round.current)
        XCTAssertEqual(Set([first.singular.spanish, second.singular.spanish]), missed)
        round.swipe(.left)
        round.swipe(.right)
        round.repeatMissed()
        XCTAssertEqual(round.total, 1)
        XCTAssertEqual(round.current?.singular.spanish, second.singular.spanish)
        round.swipe(.right)
        round.repeatMissed()
        XCTAssertEqual(round.phase, .done)
        XCTAssertEqual(round.missedCount, 0)
    }

    func testReviewAndRestart() {
        var round = PracticeRound()
        round.start(size: 3)
        let first = round.current?.singular.spanish
        round.swipe(.left)
        round.swipe(.right)
        let last = round.current?.singular.spanish
        round.swipe(.left)
        XCTAssertEqual(round.phase, .review)
        round.swipe(.left)
        XCTAssertEqual(round.current?.singular.spanish, first)
        round.swipe(.right)
        XCTAssertEqual(round.current?.singular.spanish, last)
        round.swipe(.left)
        XCTAssertEqual(round.current?.singular.spanish, first)
        round.swipe(.right)
        round.swipe(.right)
        XCTAssertEqual(round.phase, .done)
        XCTAssertEqual(round.knownCount, 1)
        round.start(size: 10)
        XCTAssertEqual(round.phase, .round)
        XCTAssertEqual(round.position, 0)
        XCTAssertEqual(round.missedCount, 0)
        XCTAssertEqual(round.total, 10)
    }
}

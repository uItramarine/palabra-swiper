enum Phase { case menu, round, review, done }
enum Swipe { case left, right }

struct PracticeRound {
    private(set) var phase: Phase = .menu
    private(set) var position = 0
    private var deck: [Word] = []
    private var missed: [Word] = []

    var total: Int { deck.count }
    var missedCount: Int { missed.count }
    var knownCount: Int { total - missedCount }
    var count: Int { phase == .review ? missedCount : total }
    var isLast: Bool { position + 1 == count }

    var current: Word? {
        switch phase {
        case .round: return deck[position]
        case .review: return missed[position]
        case .menu, .done: return nil
        }
    }

    mutating func start(size: Int) {
        begin(with: Array(words.shuffled().prefix(size)))
    }

    mutating func repeatMissed() {
        guard phase == .done, !missed.isEmpty else { return }
        begin(with: missed.shuffled())
    }

    private mutating func begin(with cards: [Word]) {
        self = PracticeRound()
        deck = cards
        if !deck.isEmpty { phase = .round }
    }

    func canSwipe(_ direction: Swipe) -> Bool {
        switch phase {
        case .round: return true
        case .review: return direction == .right || position > 0
        case .menu, .done: return false
        }
    }

    mutating func swipe(_ direction: Swipe) {
        guard canSwipe(direction) else { return }
        if phase == .review && direction == .left {
            position -= 1
            return
        }
        if phase == .round && direction == .left {
            missed.append(deck[position])
        }
        if isLast {
            phase = phase == .round && !missed.isEmpty ? .review : .done
            position = 0
        } else {
            position += 1
        }
    }
}

import Foundation

struct Question: Equatable {
    let topic: String
    let text: String
    let right: String
    let wrong: [String]

    /// שורה: נושא|שאלה|תשובה נכונה|שגויה|שגויה|שגויה
    init?(line: String) {
        let p = line.split(separator: "|").map { $0.trimmingCharacters(in: .whitespaces) }
        guard p.count == 6 else { return nil }
        topic = p[0]; text = p[1]; right = p[2]; wrong = Array(p[3...])
    }

    static func load(_ source: String) -> [Question] {
        source.split(whereSeparator: \.isNewline).compactMap { Question(line: String($0)) }
    }

    static let all: [Question] = {
        guard let url = Bundle.main.url(forResource: "questions", withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return load(text)
    }()

    static let topics = [("chagim", "חגים ושבת"), ("tanach", "תנ״ך ומצוות"), ("eretz", "ארץ ישראל"), ("klali", "ידע כללי")]
}

/// מהלך קרב: מי שלוחץ ראשון עונה; טעה – הקבוצה השנייה מקבלת את השאלה.
struct Duel {
    enum Phase: Equatable { case buzz, answering(Int), done(winner: Int?) }

    let goal: Int
    private(set) var deck: [Question]
    private(set) var options: [String] = []
    private(set) var crossed: Set<String> = []
    private(set) var scores = [0, 0]
    private(set) var phase = Phase.buzz

    var question: Question? { deck.first }
    var champion: Int? { scores.firstIndex { $0 >= goal } }

    init(questions: [Question], goal: Int, shuffle: Bool = true) {
        self.goal = goal
        deck = shuffle ? questions.shuffled() : questions
        deal(shuffle)
    }

    private mutating func deal(_ shuffle: Bool = true) {
        guard let q = deck.first else { options = []; return }
        options = [q.right] + q.wrong
        if shuffle { options.shuffle() }
        crossed = []
        phase = .buzz
    }

    mutating func buzz(_ team: Int) {
        if phase == .buzz { phase = .answering(team) }
    }

    mutating func answer(_ text: String) {
        guard case .answering(let team) = phase, let q = question, !crossed.contains(text) else { return }
        if text == q.right {
            scores[team] += 1
            phase = .done(winner: team)
        } else {
            crossed.insert(text)
            // שתי הקבוצות טעו – מגלים את התשובה
            phase = crossed.count >= 2 ? .done(winner: nil) : .answering(1 - team)
        }
    }

    mutating func giveUp() {
        if case .done = phase { return }
        phase = .done(winner: nil)
    }

    mutating func next() {
        guard !deck.isEmpty else { return }
        deck.append(deck.removeFirst())
        deal()
    }
}

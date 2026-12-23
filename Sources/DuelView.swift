import SwiftUI

/// הזירה: החצי העליון הפוך, כך ששתי הקבוצות קוראות כל אחת מהצד שלה.
struct DuelView: View {
    let game: Game
    @Environment(\.dismiss) private var dismiss
    @State private var duel: Duel

    init(game: Game) {
        self.game = game
        _duel = State(initialValue: Duel(questions: game.questions, goal: game.goal))
    }

    var body: some View {
        VStack(spacing: 0) {
            half(1).rotationEffect(.degrees(180))
            middle
            half(0)
        }
        .background(night.ignoresSafeArea())
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .sensoryFeedback(.impact(weight: .heavy), trigger: duel.phase)
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private var middle: some View {
        HStack {
            Button("יציאה") { dismiss() }
            Spacer()
            Text("\(duel.scores[0]) : \(duel.scores[1])")
                .font(.system(.title, design: .rounded).weight(.black))
                .environment(\.layoutDirection, .rightToLeft)
                .accessibilityLabel("\(game.names[0]) \(duel.scores[0]), \(game.names[1]) \(duel.scores[1])")
            Spacer()
            if case .done = duel.phase {
                Button(duel.champion == nil ? "הבאה" : "שוב") {
                    if duel.champion == nil { duel.next() } else { duel = Duel(questions: game.questions, goal: game.goal) }
                }
                .fontWeight(.bold)
                .accessibilityIdentifier("next")
            } else {
                Button("לא יודעים") { duel.giveUp() }
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 6)
        .background(.white.opacity(0.1))
    }

    private func half(_ team: Int) -> some View {
        let color = team == 0 ? tangerine : electric
        return VStack(spacing: 10) {
            if let champion = duel.champion {
                Spacer()
                Text(champion == team ? "🏆 ניצחתם!" : "כמעט! עוד סיבוב?").font(.system(.largeTitle, design: .rounded).weight(.black))
                Spacer()
            } else {
                Text(duel.question?.text ?? "")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)
                    .fixedSize(horizontal: false, vertical: false)
                content(team, color)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(color.opacity(duel.phase == .answering(team) ? 0.4 : 0.14))
    }

    @ViewBuilder private func content(_ team: Int, _ color: Color) -> some View {
        switch duel.phase {
        case .buzz:
            Button { duel.buzz(team) } label: {
                Text("\(game.names[team]) יודעים!")
                    .font(.system(.title, design: .rounded).weight(.black))
                    .foregroundStyle(team == 0 ? night : .white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(color, in: RoundedRectangle(cornerRadius: 28))
            }
            .accessibilityIdentifier("buzz\(team)")
        case .answering(let who) where who == team:
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(duel.options, id: \.self) { option in
                    Button { duel.answer(option) } label: {
                        Text(option).font(.headline).minimumScaleFactor(0.6).lineLimit(3)
                            .strikethrough(duel.crossed.contains(option))
                            .frame(maxWidth: .infinity, minHeight: 58)
                            .padding(.horizontal, 6)
                            .background(.white.opacity(duel.crossed.contains(option) ? 0.05 : 0.18), in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .disabled(duel.crossed.contains(option))
                }
            }
            Spacer(minLength: 0)
        case .answering:
            Spacer()
            Text("\(game.names[1 - team]) עונים…").font(.title3)
            Spacer()
        case .done(let winner):
            Spacer()
            Text(winner == team ? "נקודה לכם! 🎉" : "התשובה:").font(.title3.weight(.black))
            Text(duel.question?.right ?? "").font(.title2.weight(.bold)).multilineTextAlignment(.center)
            Spacer()
        }
    }
}

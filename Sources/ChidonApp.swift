import SwiftUI

let tangerine = Color(red: 0.98, green: 0.52, blue: 0.05)
let electric = Color(red: 0.16, green: 0.33, blue: 0.93)
let night = Color(red: 0.05, green: 0.05, blue: 0.07)

@main
struct ChidonApp: App {
    @AppStorage("seenGuide") private var seenGuide = false

    var body: some Scene {
        WindowGroup {
            SetupView()
                .fullScreenCover(isPresented: Binding(get: { !seenGuide }, set: { seenGuide = !$0 })) {
                    GuideView { seenGuide = true }.arena()
                }
                .arena()
        }
    }
}

extension View {
    func arena() -> some View {
        environment(\.layoutDirection, .rightToLeft)
            .environment(\.locale, Locale(identifier: "he_IL"))
            .preferredColorScheme(.dark)
            .tint(tangerine)
    }
}

struct Game: Identifiable { let id = UUID(); let questions: [Question]; let goal: Int; let names: [String] }

struct SetupView: View {
    @AppStorage("seenGuide") private var seenGuide = false
    @AppStorage("teamA") private var teamA = "הכתומים"
    @AppStorage("teamB") private var teamB = "הכחולים"
    @AppStorage("goal") private var goal = 5
    @State private var picked = Set(Question.topics.map(\.0))
    @State private var game: Game? = nil

    private var questions: [Question] { Question.all.filter { picked.contains($0.topic) } }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HStack {
                    Spacer()
                    Button { seenGuide = false } label: { Image(systemName: "questionmark.circle").font(.title) }
                        .accessibilityLabel("איך משחקים")
                }
                Text("חידון ראש בראש").font(.system(.largeTitle, design: .rounded).weight(.black))
                    .multilineTextAlignment(.center)
                Text("טלפון אחד באמצע השולחן, שתי קבוצות, מי לוחץ ראשון").multilineTextAlignment(.center)
                HStack(spacing: 12) {
                    team($teamA, color: tangerine, label: "שם הקבוצה הראשונה")
                    Text("נגד").font(.headline)
                    team($teamB, color: electric, label: "שם הקבוצה השנייה")
                }
                VStack(spacing: 10) {
                    ForEach(Question.topics, id: \.0) { id, title in
                        Toggle(title, isOn: Binding(get: { picked.contains(id) }, set: { on in
                            if on { picked.insert(id) } else { picked.remove(id) }
                        }))
                        .font(.title3)
                    }
                }
                .padding(16)
                .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
                Picker("משחקים עד", selection: $goal) {
                    ForEach([5, 10, 15], id: \.self) { Text("עד \($0)").tag($0) }
                }
                .pickerStyle(.segmented)
                Button {
                    game = Game(questions: questions, goal: goal, names: [teamA, teamB])
                } label: {
                    Text("לזירה!").font(.system(.title, design: .rounded).weight(.black))
                        .frame(maxWidth: .infinity, minHeight: 62).foregroundStyle(night)
                }
                .buttonStyle(.borderedProminent)
                .disabled(questions.isEmpty)
                .accessibilityIdentifier("start")
                Text("\(questions.count) שאלות · בלי אינטרנט").font(.footnote)
                Text("מיזם הכלים של גילעד רחמים · בחינם, בלי הרשמה ובלי פרסומות").font(.footnote).multilineTextAlignment(.center)
                HStack(spacing: 24) {
                    Link("כתבו לנו", destination: URL(string: "mailto:info@hakelim.com")!)
                    Link("פרטיות", destination: URL(string: "https://hakelim.com/kelim/pratiut/")!)
                }
                .font(.footnote)
            }
            .padding(20)
        }
        .background(night.ignoresSafeArea())
        .fullScreenCover(item: $game) { g in DuelView(game: g).arena() }
    }

    private func team(_ name: Binding<String>, color: Color, label: String) -> some View {
        TextField(label, text: name)
            .multilineTextAlignment(.center)
            .font(.headline)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .padding(12)
            .background(color.opacity(0.35), in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(color, lineWidth: 3))
            .accessibilityLabel(label)
    }
}

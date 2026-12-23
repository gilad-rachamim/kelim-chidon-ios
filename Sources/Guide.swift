import SwiftUI

/// הדרכה ראשונה: ציור של השולחן במקום שקופיות.
struct GuideView: View {
    let finish: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                HStack {
                    Spacer()
                    Button("דלג", action: finish)
                }
                Text("ככה משחקים").font(.system(.largeTitle, design: .rounded).weight(.black))
                seat("הקבוצה הכחולה יושבת כאן", electric, .white)
                VStack(spacing: 8) {
                    Image(systemName: "iphone").font(.system(size: 60))
                    Text("מניחים את הטלפון באמצע")
                }
                .padding(.vertical, 8)
                seat("הקבוצה הכתומה יושבת מולה", tangerine, night)
                Text("השאלה מופיעה לשני הצדדים. מי שלוחץ ראשון \"יודעים!\" עונה. טעיתם? התור עובר לקבוצה השנייה.")
                    .font(.title3).multilineTextAlignment(.center)
                Button(action: finish) {
                    Text("הבנו, מתחילים").font(.title3.bold()).frame(maxWidth: .infinity, minHeight: 48).foregroundStyle(night)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("guideDone")
            }
            .padding(24)
        }
        .background(night.ignoresSafeArea())
    }

    private func seat(_ text: String, _ color: Color, _ ink: Color) -> some View {
        Text(text).font(.headline).foregroundStyle(ink).frame(maxWidth: .infinity, minHeight: 56)
            .background(color, in: RoundedRectangle(cornerRadius: 20))
    }
}

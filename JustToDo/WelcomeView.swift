import SwiftUI

struct WelcomeView: View {
    let onStart: () -> Void
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 52

    private let arcs: [ClockArc] = [
        ClockArc(id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
                 start: 600, end: 660, label: "企画書", range: "10:00–11:00", style: .selected),
        ClockArc(id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
                 start: 660, end: 690, label: "打ち合わせ", range: "11:00–11:30", style: .normal),
        ClockArc(id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!,
                 start: 120, end: 150, label: "読書", range: "14:00–14:30", style: .selected),
        ClockArc(id: UUID(uuidString: "44444444-4444-4444-4444-444444444444")!,
                 start: 360, end: 420, label: "運動", range: "18:00–19:00", style: .selected),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: -12) {
                Text("JUST DO")
                Text("TIME")
            }
            .font(.system(size: titleSize, weight: .black))
            .tracking(-1.6)
            .foregroundStyle(Color.jtInk)
            .padding(.top, 24)
            .minimumScaleFactor(0.6)
            .accessibilityElement(children: .combine)

            Text("時間と、やることを\nひとつに。")
                .font(.title.weight(.bold))
                .lineSpacing(6)
                .foregroundStyle(Color.jtInk)
                .padding(.top, 20)

            Text("やることが、時間の中にある。\nだから、迷わず進める。")
                .font(.subheadline)
                .lineSpacing(4)
                .foregroundStyle(Color.jtMute)
                .padding(.top, 14)

            ClockView(arcs: arcs, handsMinutes: 610, labels: .compact,
                      spoken: "予定が並んだ時計のイメージ")
                .frame(maxHeight: .infinity)
                .padding(.vertical, 8)

            Button(action: onStart) {
                HStack {
                    Spacer()
                    Text("はじめる")
                    Spacer()
                }
                .overlay(alignment: .trailing) {
                    Image(systemName: "arrow.right").padding(.trailing, 20)
                }
            }
            .buttonStyle(FilledButtonStyle())
            .padding(.bottom, 12)
            .accessibilityHint("今日の画面を開きます")
        }
        .padding(.horizontal, 28)
        .jtScreen()
    }
}

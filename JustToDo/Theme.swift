import SwiftUI
import UIKit

enum AppLinks {
    static let support = URL(string: "https://www.givetex.org/apps/justtodo/support/")!
    static let privacy = URL(string: "https://www.givetex.org/apps/justtodo/privacy/")!
    static let home = URL(string: "https://www.givetex.org/apps/justtodo/")!
}

enum Haptics {
    static var enabled: Bool {
        if UserDefaults.standard.object(forKey: "hapticsEnabled") == nil { return true }
        return UserDefaults.standard.bool(forKey: "hapticsEnabled")
    }

    static func light() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func medium() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func success() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }

    static func selection() {
        guard enabled else { return }
        UISelectionFeedbackGenerator().selectionChanged()
    }
}

extension Color {
    static let jtBlue = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.38, green: 0.64, blue: 1.00, alpha: 1)
            : UIColor(red: 0.03, green: 0.38, blue: 1.00, alpha: 1)
    })
    static let jtInk = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.96, green: 0.96, blue: 0.97, alpha: 1)
            : UIColor(red: 0.04, green: 0.04, blue: 0.05, alpha: 1)
    })
    static let jtMute = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.68, green: 0.68, blue: 0.72, alpha: 1)
            : UIColor(red: 0.45, green: 0.45, blue: 0.48, alpha: 1)
    })
    static let jtTrack = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.18, green: 0.18, blue: 0.20, alpha: 1)
            : UIColor(red: 0.945, green: 0.945, blue: 0.955, alpha: 1)
    })
    static let jtArc = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.38, green: 0.38, blue: 0.42, alpha: 1)
            : UIColor(red: 0.82, green: 0.82, blue: 0.84, alpha: 1)
    })
    static let jtLine = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.28, green: 0.28, blue: 0.31, alpha: 1)
            : UIColor(red: 0.90, green: 0.90, blue: 0.92, alpha: 1)
    })
    static let jtRed = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 1.00, green: 0.42, blue: 0.38, alpha: 1)
            : UIColor(red: 0.93, green: 0.22, blue: 0.20, alpha: 1)
    })
    static let jtChip = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.14, green: 0.22, blue: 0.38, alpha: 1)
            : UIColor(red: 0.89, green: 0.93, blue: 1.00, alpha: 1)
    })
    static let jtBackground = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.07, green: 0.07, blue: 0.08, alpha: 1)
            : UIColor.white
    })
    static let jtCardFill = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.12, green: 0.12, blue: 0.14, alpha: 1)
            : UIColor.white
    })
    static let jtOnAccent = Color.white
    static let jtOnInk = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.07, green: 0.07, blue: 0.08, alpha: 1)
            : UIColor.white
    })
}

extension View {
    func jtCard() -> some View {
        background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.jtCardFill)
                .shadow(color: .black.opacity(0.10), radius: 18, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.jtLine.opacity(0.8), lineWidth: 1)
        )
    }

    func jtScreen() -> some View {
        background(Color.jtBackground.ignoresSafeArea())
    }
}

struct FilledButtonStyle: ButtonStyle {
    var fill: Color = .jtInk
    var foreground: Color = .jtOnInk
    var stroke: Color? = nil

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(fill))
            .overlay {
                if let stroke {
                    RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(stroke, lineWidth: 1)
                }
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.86 : 1)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }
}

struct CircleArrowButton: View {
    let systemName: String
    let label: String
    var enabled = true
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.selection()
            action()
        } label: {
            Image(systemName: systemName)
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.jtInk)
                .frame(width: 48, height: 48)
                .background(Circle().fill(Color.jtCardFill))
                .overlay(Circle().stroke(Color.jtLine, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
        .accessibilityLabel(label)
    }
}

struct TagChip: View {
    let tag: TaskTag

    var body: some View {
        Text(tag.rawValue)
            .font(.caption.weight(.semibold))
            .foregroundStyle(tag == .work ? Color.jtBlue : Color.jtMute)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(Capsule().fill(tag == .work ? Color.jtChip : Color.jtTrack))
            .accessibilityLabel("分類 \(tag.rawValue)")
    }
}

struct StateLabel: View {
    let state: TaskState
    var pausedText: String? = nil

    var body: some View {
        HStack(spacing: 7) {
            Circle().fill(state.color).frame(width: 8, height: 8)
            Text(pausedText ?? state.text)
                .font(.caption.weight(.semibold))
                .tracking(0.6)
                .foregroundStyle(state.color)
        }
        .accessibilityElement(children: .combine)
    }
}

struct EmptyStateCard: View {
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "clock")
                .font(.largeTitle)
                .foregroundStyle(Color.jtBlue)
                .accessibilityHidden(true)
            Text(title)
                .font(.headline)
                .foregroundStyle(Color.jtInk)
                .multilineTextAlignment(.center)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Color.jtMute)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(FilledButtonStyle(fill: .jtBlue))
                    .padding(.top, 4)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .jtCard()
    }
}

struct CheckToggleButton: View {
    let isDone: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                .font(.title2)
                .foregroundStyle(isDone ? Color.jtBlue : Color.jtArc)
                .symbolEffect(.bounce, value: isDone)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isDone ? "完了を取り消す" : "完了にする")
        .accessibilityAddTraits(isDone ? .isSelected : [])
    }
}

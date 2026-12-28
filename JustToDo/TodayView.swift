import SwiftUI

extension View {
    func routeDestinations() -> some View {
        navigationDestination(for: Route.self) { route in
            switch route {
            case .detail(let id): TaskDetailView(id: id)
            case .focus(let id): FocusView(id: id)
            }
        }
    }
}

func amPm(_ half: Int) -> String { half == 0 ? "午前" : "午後" }

struct TodayView: View {
    @EnvironmentObject private var store: TaskStore
    @State private var showEditor = false

    private var dateText: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M月d日 EEEE"
        return f.string(from: store.now)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                header
                VStack(alignment: .leading, spacing: 4) {
                    Text("今日")
                        .font(.largeTitle.weight(.heavy))
                        .foregroundStyle(Color.jtInk)
                    Text(dateText)
                        .font(.subheadline)
                        .foregroundStyle(Color.jtMute)
                }
                .padding(.horizontal, 20)
                .padding(.top, 6)
                .accessibilityElement(children: .combine)

                let selected = store.selected
                let half = selected.map { store.half(of: $0) } ?? store.nowHalf
                ClockView(
                    arcs: store.arcs(half: half, selected: selected?.id),
                    handsMinutes: store.nowMinutes,
                    caption: amPm(half),
                    centerText: store.nowText,
                    spoken: "現在 \(amPm(store.nowHalf)) \(store.nowText)。表示中は\(amPm(half))の予定"
                )
                .frame(maxHeight: .infinity)
                .padding(.horizontal, 8)

                if let selected {
                    TodayCard(task: selected)
                        .padding(.horizontal, 14)
                        .padding(.bottom, 8)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                } else {
                    emptyState
                }
            }
            .jtScreen()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showEditor) { TaskEditorView() }
            .routeDestinations()
            .animation(.spring(response: 0.38, dampingFraction: 0.86), value: store.selected?.id)
        }
    }

    private var header: some View {
        HStack {
            Text("JUST DO TIME")
                .font(.title3.weight(.black))
                .tracking(-0.5)
                .foregroundStyle(Color.jtInk)
            Spacer()
            Button {
                Haptics.selection()
                store.selectedID = nil
            } label: {
                Image(systemName: "calendar")
                    .font(.title3)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("今の予定に戻る")
            Button {
                Haptics.light()
                showEditor = true
            } label: {
                Image(systemName: "plus")
                    .font(.title2)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("タスクを追加")
        }
        .foregroundStyle(Color.jtInk)
        .padding(.horizontal, 16)
        .padding(.top, 4)
    }

    private var emptyState: some View {
        EmptyStateCard(
            title: "今日のやることを登録しよう",
            message: "時間を決めると、時計の円に予定が並びます。",
            actionTitle: "タスクを追加"
        ) {
            Haptics.light()
            showEditor = true
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 8)
    }
}

struct TodayCard: View {
    let task: TaskItem
    @EnvironmentObject private var store: TaskStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let state = store.state(task)
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                CircleArrowButton(systemName: "chevron.left", label: "前のタスク", enabled: store.hasPrev) {
                    store.step(-1)
                }
                NavigationLink(value: Route.detail(task.id)) {
                    VStack(alignment: .leading, spacing: 4) {
                        StateLabel(state: state)
                        Text(task.title)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Color.jtInk)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                        HStack(spacing: 8) {
                            Text(task.rangeText()).foregroundStyle(Color.jtMute)
                            if state == .running {
                                Text("残り\(store.remainingMinutes(task))分")
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color.jtBlue)
                            }
                            if let late = store.lateText(task) {
                                Text(late).fontWeight(.bold).foregroundStyle(Color.jtRed)
                            }
                        }
                        .font(.callout)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                CircleArrowButton(systemName: "chevron.right", label: "次のタスク", enabled: store.hasNext) {
                    store.step(1)
                }
            }

            Button {
                withAnimation(reduceMotion ? nil : .spring(response: 0.34, dampingFraction: 0.78)) {
                    store.toggleDone(task.id)
                }
                if task.isDone {
                    Haptics.light()
                } else {
                    Haptics.success()
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: task.isDone ? "arrow.uturn.backward.circle.fill" : "checkmark.circle.fill")
                        .symbolEffect(.bounce, value: task.isDone)
                    Text(task.isDone ? "完了を取り消す" : "このタスクを完了する")
                }
            }
            .buttonStyle(FilledButtonStyle(fill: task.isDone ? .jtTrack : .jtBlue,
                                           foreground: task.isDone ? .jtInk : .jtOnAccent))
            .accessibilityHint(task.isDone ? "未完了に戻します" : "この予定を完了にします")

            if let next = store.next(after: task) {
                Divider().overlay(Color.jtLine)
                NavigationLink(value: Route.detail(next.id)) {
                    HStack(spacing: 10) {
                        Circle().fill(Color.jtMute).frame(width: 8, height: 8)
                        Text("NEXT").font(.caption.weight(.semibold)).foregroundStyle(Color.jtMute)
                        Text(hm(next.startMin)).font(.footnote).foregroundStyle(Color.jtMute).monospacedDigit()
                        Text(next.title).font(.subheadline.weight(.semibold)).foregroundStyle(Color.jtInk)
                            .lineLimit(1)
                        Spacer()
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold))
                            .foregroundStyle(Color.jtMute)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .jtCard()
    }
}

import SwiftUI

struct TaskDetailView: View {
    @State var id: UUID
    @EnvironmentObject private var store: TaskStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showEditor = false
    @State private var confirmDelete = false

    private var index: Int? { store.sorted.firstIndex { $0.id == id } }

    var body: some View {
        Group {
            if let task = store.task(id) {
                content(task)
            } else {
                EmptyStateCard(
                    title: "タスクが見つかりません",
                    message: "削除されたか、一覧から外れた可能性があります。",
                    actionTitle: "戻る"
                ) { dismiss() }
                .padding(20)
            }
        }
        .jtScreen()
        .navigationTitle("タスク詳細")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("編集する", systemImage: "pencil") { showEditor = true }
                    Button(store.task(id)?.isDone == true ? "完了を取り消す" : "完了にする",
                           systemImage: "checkmark.circle") {
                        toggleDone()
                    }
                    Button("削除する", systemImage: "trash", role: .destructive) {
                        confirmDelete = true
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .accessibilityLabel("その他の操作")
                }
            }
        }
        .sheet(isPresented: $showEditor) {
            if let task = store.task(id) { TaskEditorView(editing: task) }
        }
        .confirmationDialog("このタスクを削除しますか？", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("削除する", role: .destructive) {
                Haptics.warning()
                store.delete(id)
                dismiss()
            }
        }
    }

    private func toggleDone() {
        guard let task = store.task(id) else { return }
        withAnimation(reduceMotion ? nil : .spring(response: 0.34, dampingFraction: 0.78)) {
            store.toggleDone(id)
        }
        if task.isDone { Haptics.light() } else { Haptics.success() }
    }

    private func move(_ delta: Int) {
        guard let i = index else { return }
        let j = min(max(i + delta, 0), store.sorted.count - 1)
        id = store.sorted[j].id
        store.selectedID = id
    }

    private func content(_ task: TaskItem) -> some View {
        let half = store.half(of: task)
        let state = store.state(task)
        return VStack(spacing: 0) {
            ClockView(
                arcs: store.arcs(half: half, selected: task.id, running: false),
                handsMinutes: Double(task.startMin),
                caption: "\(amPm(half)) ・ 開始",
                centerText: hm(task.startMin),
                spoken: "\(task.title)、\(amPm(half))\(task.rangeText())"
            )
            .frame(maxHeight: .infinity)
            .padding(.horizontal, 8)

            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    CircleArrowButton(systemName: "chevron.left", label: "前のタスク",
                                      enabled: (index ?? 0) > 0) { move(-1) }
                    VStack(alignment: .leading, spacing: 6) {
                        StateLabel(state: state)
                        Text(task.title)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Color.jtInk)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                        Text(task.rangeText())
                            .font(.body)
                            .foregroundStyle(Color.jtMute)
                            .monospacedDigit()
                        TagChip(tag: task.tag)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    CircleArrowButton(systemName: "chevron.right", label: "次のタスク",
                                      enabled: (index ?? 0) < store.sorted.count - 1) { move(1) }
                }

                if store.isWaitingToStart(task) {
                    if let late = store.lateText(task) {
                        Text("\(late)。遅れた分は赤で記録されます")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.jtRed)
                    } else {
                        Text("開始から1分以内にスタートすれば遅刻になりません")
                            .font(.subheadline)
                            .foregroundStyle(Color.jtMute)
                    }
                } else if let late = store.lateText(task) {
                    Text("\(late)で記録済み")
                        .font(.subheadline)
                        .foregroundStyle(Color.jtRed)
                }

                if !task.note.isEmpty {
                    Text(task.note)
                        .font(.subheadline)
                        .foregroundStyle(Color.jtMute)
                        .padding(.horizontal, 4)
                }

                Button {
                    toggleDone()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: task.isDone ? "arrow.uturn.backward.circle.fill" : "checkmark.circle.fill")
                        Text(task.isDone ? "完了を取り消す" : "完了にする")
                    }
                }
                .buttonStyle(FilledButtonStyle(fill: task.isDone ? .jtTrack : .jtBlue,
                                               foreground: task.isDone ? .jtInk : .jtOnAccent))

                HStack(spacing: 10) {
                    Button { showEditor = true } label: { Text("編集する") }
                        .buttonStyle(FilledButtonStyle(fill: .jtCardFill, foreground: .jtInk, stroke: .jtLine))
                        .frame(width: 112)
                    NavigationLink(value: Route.focus(task.id)) {
                        HStack {
                            Image(systemName: "scope")
                            Text("集中をはじめる")
                            Spacer()
                            Image(systemName: "arrow.right")
                        }
                        .padding(.horizontal, 18)
                    }
                    .buttonStyle(FilledButtonStyle())
                    .disabled(task.isDone)
                    .opacity(task.isDone ? 0.4 : 1)
                    .accessibilityHint(task.isDone ? "完了したタスクでは使えません" : "集中モードを開きます")
                }
            }
            .padding(16)
            .jtCard()
            .padding(.horizontal, 14)
            .padding(.bottom, 8)
        }
    }
}

import SwiftUI

struct TaskEditorView: View {
    var editing: TaskItem? = nil
    @EnvironmentObject private var store: TaskStore
    @Environment(\.dismiss) private var dismiss
    @FocusState private var titleFocused: Bool

    @State private var title = ""
    @State private var shortTitle = ""
    @State private var start = Date()
    @State private var end = Date()
    @State private var tag: TaskTag = .work
    @State private var note = ""

    private let durations = [15, 30, 45, 60, 90]

    private func date(_ minutes: Int) -> Date {
        Calendar.current.date(bySettingHour: min(minutes, 1439) / 60,
                              minute: min(minutes, 1439) % 60,
                              second: 0, of: Date()) ?? Date()
    }

    private func minutes(_ d: Date) -> Int {
        let c = Calendar.current.dateComponents([.hour, .minute], from: d)
        return (c.hour ?? 0) * 60 + (c.minute ?? 0)
    }

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var valid: Bool {
        !trimmedTitle.isEmpty && minutes(end) > minutes(start)
    }

    private var draft: TaskItem {
        var task = editing ?? TaskItem(title: trimmedTitle, startMin: minutes(start), endMin: minutes(end))
        task.title = trimmedTitle
        task.shortTitle = shortTitle
        task.startMin = minutes(start)
        task.endMin = minutes(end)
        task.tag = tag
        task.note = note
        return task
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("やること") {
                    TextField("例：企画書を仕上げる", text: $title)
                        .focused($titleFocused)
                        .submitLabel(.next)
                    TextField("時計に表示する短い名前（任意）", text: $shortTitle)
                }
                Section("時間") {
                    DatePicker("開始", selection: $start, displayedComponents: .hourAndMinute)
                    DatePicker("終了", selection: $end, displayedComponents: .hourAndMinute)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(durations, id: \.self) { minutesValue in
                                Button("\(minutesValue)分") {
                                    applyDuration(minutesValue)
                                }
                                .buttonStyle(.bordered)
                                .tint(currentDuration == minutesValue ? Color.jtBlue : Color.jtMute)
                            }
                        }
                    }
                    .accessibilityLabel("所要時間")
                    if minutes(end) <= minutes(start) {
                        Text("終了は開始より後にしてください")
                            .font(.footnote)
                            .foregroundStyle(Color.jtRed)
                    }
                    let overlaps = store.overlappingTitles(for: draft)
                    if valid && !overlaps.isEmpty {
                        Text("時間が重なっています：\(overlaps.joined(separator: "、"))")
                            .font(.footnote)
                            .foregroundStyle(Color.jtRed)
                    }
                }
                Section("分類") {
                    Picker("分類", selection: $tag) {
                        ForEach(TaskTag.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }
                Section("メモ") {
                    TextField("メモ", text: $note, axis: .vertical).lineLimit(2...6)
                }
            }
            .navigationTitle(editing == nil ? "タスクを追加" : "タスクを編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .disabled(!valid)
                        .fontWeight(.semibold)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("完了") { titleFocused = false }
                }
            }
            .onAppear(perform: load)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    private var currentDuration: Int { max(0, minutes(end) - minutes(start)) }

    private func applyDuration(_ value: Int) {
        Haptics.selection()
        let startMin = minutes(start)
        end = date(min(startMin + value, 1439))
        if minutes(end) <= startMin {
            end = date(1439)
        }
    }

    private func load() {
        if let t = editing {
            title = t.title
            shortTitle = t.shortTitle
            tag = t.tag
            note = t.note
            start = date(t.startMin)
            end = date(t.endMin)
        } else {
            let s = store.suggestedStart()
            start = date(s)
            end = date(min(s + 30, 1439))
            titleFocused = true
        }
    }

    private func save() {
        guard valid else {
            Haptics.warning()
            return
        }
        var task = editing ?? TaskItem(title: "", startMin: 0, endMin: 0)
        task.title = trimmedTitle
        task.shortTitle = shortTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        task.startMin = minutes(start)
        task.endMin = minutes(end)
        task.tag = tag
        task.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        store.upsert(task)
        Haptics.success()
        dismiss()
    }
}

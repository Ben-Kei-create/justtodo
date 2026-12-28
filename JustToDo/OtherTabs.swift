import SwiftUI

struct TaskListView: View {
    @EnvironmentObject private var store: TaskStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showEditor = false
    @State private var editing: TaskItem?
    @State private var pendingDelete: TaskItem?

    var body: some View {
        NavigationStack {
            Group {
                if store.tasks.isEmpty {
                    ScrollView {
                        EmptyStateCard(
                            title: "タスクはまだありません",
                            message: "右上の＋から、今日のやることを追加できます。",
                            actionTitle: "タスクを追加"
                        ) {
                            Haptics.light()
                            showEditor = true
                        }
                        .padding(16)
                    }
                } else {
                    List {
                        ForEach(store.sorted) { task in
                            NavigationLink(value: Route.detail(task.id)) {
                                HStack(spacing: 8) {
                                    CheckToggleButton(isDone: task.isDone) {
                                        withAnimation(reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.76)) {
                                            store.toggleDone(task.id)
                                        }
                                        if task.isDone { Haptics.light() } else { Haptics.success() }
                                    }
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(task.title)
                                            .font(.body.weight(.semibold))
                                            .strikethrough(task.isDone)
                                            .foregroundStyle(task.isDone ? Color.jtMute : Color.jtInk)
                                        HStack(spacing: 8) {
                                            Text(task.rangeText())
                                                .font(.subheadline)
                                                .foregroundStyle(Color.jtMute)
                                                .monospacedDigit()
                                            if let late = store.lateText(task), !task.isDone {
                                                Text(late)
                                                    .font(.caption.weight(.semibold))
                                                    .foregroundStyle(Color.jtRed)
                                            }
                                        }
                                    }
                                    Spacer(minLength: 8)
                                    TagChip(tag: task.tag)
                                }
                                .padding(.vertical, 4)
                            }
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button {
                                    withAnimation(reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.76)) {
                                        store.toggleDone(task.id)
                                    }
                                    if task.isDone { Haptics.light() } else { Haptics.success() }
                                } label: {
                                    Label(task.isDone ? "未完了" : "完了",
                                          systemImage: task.isDone ? "arrow.uturn.backward" : "checkmark")
                                }
                                .tint(Color.jtBlue)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    pendingDelete = task
                                } label: {
                                    Label("削除", systemImage: "trash")
                                }
                                Button {
                                    editing = task
                                } label: {
                                    Label("編集", systemImage: "pencil")
                                }
                                .tint(Color.jtInk)
                            }
                        }
                        .onMove { source, destination in
                            store.move(from: source, to: destination)
                            Haptics.selection()
                        }
                        .onDelete { offsets in
                            store.delete(at: offsets, in: store.sorted)
                            Haptics.warning()
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            }
            .jtScreen()
            .navigationTitle("タスク")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if !store.tasks.isEmpty { EditButton() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Haptics.light()
                        showEditor = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("タスクを追加")
                }
            }
            .sheet(isPresented: $showEditor) { TaskEditorView() }
            .sheet(item: $editing) { task in
                TaskEditorView(editing: task)
            }
            .confirmationDialog("このタスクを削除しますか？",
                                isPresented: Binding(
                                    get: { pendingDelete != nil },
                                    set: { if !$0 { pendingDelete = nil } }
                                ),
                                titleVisibility: .visible) {
                Button("削除する", role: .destructive) {
                    if let pendingDelete {
                        store.delete(pendingDelete.id)
                        Haptics.warning()
                    }
                    pendingDelete = nil
                }
            }
            .routeDestinations()
        }
    }
}

struct StatsView: View {
    @EnvironmentObject private var store: TaskStore

    private var planned: Int { store.tasks.reduce(0) { $0 + $1.duration } }
    private var focused: Int { store.tasks.reduce(0) { $0 + $1.focusedSeconds } / 60 }
    private var late: Int { Int(store.tasks.reduce(0) { $0 + store.lateMinutes($1) }.rounded()) }
    private var done: Int { store.tasks.filter(\.isDone).count }

    var body: some View {
        NavigationStack {
            Group {
                if store.tasks.isEmpty {
                    ScrollView {
                        EmptyStateCard(
                            title: "まだ集計できる予定がありません",
                            message: "タスクを追加すると、完了数や集中した時間がここに並びます。"
                        )
                        .padding(16)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 14) {
                            HStack(spacing: 12) {
                                tile("完了", "\(done)/\(store.tasks.count)")
                                tile("集中した時間", "\(focused)分")
                            }
                            HStack(spacing: 12) {
                                tile("予定の合計", plannedText)
                                tile("遅刻の合計", "\(late)分")
                            }

                            VStack(alignment: .leading, spacing: 12) {
                                Text("分類ごとの予定時間")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color.jtInk)
                                ForEach(TaskTag.allCases) { tag in
                                    let minutes = store.tasks.filter { $0.tag == tag }.reduce(0) { $0 + $1.duration }
                                    HStack(spacing: 10) {
                                        Text(tag.rawValue)
                                            .font(.subheadline)
                                            .foregroundStyle(Color.jtInk)
                                            .frame(width: 84, alignment: .leading)
                                        GeometryReader { g in
                                            Capsule().fill(Color.jtTrack)
                                            Capsule().fill(Color.jtBlue)
                                                .frame(width: planned == 0 ? 0 : g.size.width * CGFloat(minutes) / CGFloat(max(planned, 1)))
                                        }
                                        .frame(height: 10)
                                        Text("\(minutes)分")
                                            .font(.caption)
                                            .foregroundStyle(Color.jtMute)
                                            .frame(width: 52, alignment: .trailing)
                                            .monospacedDigit()
                                    }
                                    .accessibilityElement(children: .combine)
                                    .accessibilityLabel("\(tag.rawValue) \(minutes)分")
                                }
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .jtCard()
                        }
                        .padding(16)
                    }
                }
            }
            .jtScreen()
            .navigationTitle("統計")
        }
    }

    private var plannedText: String {
        if planned >= 60 {
            return "\(planned / 60)時間\(planned % 60)分"
        }
        return "\(planned)分"
    }

    private func tile(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption).foregroundStyle(Color.jtMute)
            Text(value)
                .font(.title.weight(.bold))
                .foregroundStyle(Color.jtInk)
                .monospacedDigit()
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .jtCard()
        .accessibilityElement(children: .combine)
    }
}

struct SettingsView: View {
    @EnvironmentObject private var store: TaskStore
    @AppStorage("hasStarted") private var hasStarted = true
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @State private var confirmClear = false
    @State private var confirmReset = false

    private var versionText: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section("操作") {
                    Toggle("触覚フィードバック", isOn: $hapticsEnabled)
                    Button("はじめの画面をもう一度見る") { hasStarted = false }
                    Button("サンプルのタスクに戻す") { confirmReset = true }
                }
                Section("サポート") {
                    Link("サポート", destination: AppLinks.support)
                    Link("プライバシーポリシー", destination: AppLinks.privacy)
                    Link("JUST DO TIME の紹介ページ", destination: AppLinks.home)
                }
                Section {
                    Button("すべてのタスクを削除", role: .destructive) { confirmClear = true }
                }
                Section("このアプリについて") {
                    LabeledContent("バージョン", value: versionText)
                    LabeledContent("保存", value: "端末内のみ")
                    Text("アカウント登録は不要です。タスクは iPhone / iPad の中にだけ保存されます。")
                        .font(.footnote)
                        .foregroundStyle(Color.jtMute)
                }
            }
            .navigationTitle("設定")
            .confirmationDialog("すべてのタスクを削除しますか？", isPresented: $confirmClear,
                                titleVisibility: .visible) {
                Button("削除する", role: .destructive) {
                    store.clearAll()
                    Haptics.warning()
                }
            }
            .confirmationDialog("サンプルのタスクに戻しますか？", isPresented: $confirmReset,
                                titleVisibility: .visible) {
                Button("戻す") {
                    store.resetSamples()
                    Haptics.medium()
                }
            }
        }
    }
}

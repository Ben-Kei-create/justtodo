import SwiftUI
import Combine

struct ContentView: View {
    @StateObject private var store = TaskStore()
    @AppStorage("hasStarted") private var hasStarted = false
    @Environment(\.scenePhase) private var scenePhase
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        Group {
            if hasStarted {
                MainTabs()
            } else {
                WelcomeView {
                    Haptics.medium()
                    hasStarted = true
                }
            }
        }
        .environmentObject(store)
        .tint(.jtBlue)
        .onReceive(timer) { _ in store.tick() }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { store.flush() }
        }
    }
}

struct MainTabs: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("今日", systemImage: "house.fill") }
            TaskListView()
                .tabItem { Label("タスク", systemImage: "checklist") }
            StatsView()
                .tabItem { Label("統計", systemImage: "chart.bar.fill") }
            SettingsView()
                .tabItem { Label("設定", systemImage: "gearshape") }
        }
    }
}

#Preview {
    ContentView()
}

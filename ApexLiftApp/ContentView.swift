import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab = 0
    @State private var hasSeededData = false

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "house.fill")
                }
                .tag(0)

            TrainingView()
                .tabItem {
                    Label("Training", systemImage: "figure.strengthtraining.traditional")
                }
                .tag(1)

            InsightsView()
                .tabItem {
                    Label("Insights", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(2)
        }
        .tint(ApexTheme.electricAmber)
        .preferredColorScheme(.dark)
        .onAppear {
            // Set global appearance
            UITabBar.appearance().backgroundColor = UIColor(ApexTheme.darkGray)
            UITabBar.appearance().unselectedItemTintColor = UIColor(ApexTheme.textSecondary)

            // Seed database on first launch
            if !hasSeededData {
                DataSeeder.seedDatabase(modelContext: modelContext)
                hasSeededData = true
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Exercise.self, WorkoutSeries.self, WorkoutSession.self, SetLog.self])
}

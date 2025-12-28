import SwiftUI
import SwiftData

@main
struct ApexLiftApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            Exercise.self,
            WorkoutSeries.self,
            WorkoutSession.self,
            SetLog.self
        ])
    }
}

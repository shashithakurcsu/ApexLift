import Foundation
import SwiftUI
import ActivityKit

/// Manages Dynamic Island display for tempo metronome
@available(iOS 16.2, *)
class TempoMetronome {
    static let shared = TempoMetronome()

    private var currentActivity: Activity<TempoMetronomeAttributes>?

    private init() {}

    // MARK: - Public API

    /// Start the tempo metronome in Dynamic Island
    func start(tempo: String, exerciseName: String) {
        let phases = TempoParser.parse(tempo)

        let attributes = TempoMetronomeAttributes(
            tempo: tempo,
            exerciseName: exerciseName,
            totalDuration: phases.totalDuration
        )

        let initialState = TempoMetronomeAttributes.ContentState(
            currentPhase: "Eccentric",
            phaseProgress: 0.0,
            repCount: 0,
            isActive: true
        )

        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: .init(state: initialState, staleDate: nil)
            )
            currentActivity = activity
            print("✅ Dynamic Island metronome started")
        } catch {
            print("⚠️ Failed to start Dynamic Island: \(error)")
        }
    }

    /// Update the metronome state
    func update(phase: TempoParser.RepPhase, progress: Double, repCount: Int) {
        guard let activity = currentActivity else { return }

        let state = TempoMetronomeAttributes.ContentState(
            currentPhase: phase.name,
            phaseProgress: progress,
            repCount: repCount,
            isActive: true
        )

        Task {
            await activity.update(.init(state: state, staleDate: nil))
        }
    }

    /// Stop the metronome
    func stop() {
        guard let activity = currentActivity else { return }

        Task {
            await activity.end(nil, dismissalPolicy: .immediate)
            currentActivity = nil
            print("⏹️ Dynamic Island metronome stopped")
        }
    }
}

// MARK: - Activity Attributes

@available(iOS 16.2, *)
struct TempoMetronomeAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var currentPhase: String
        var phaseProgress: Double
        var repCount: Int
        var isActive: Bool
    }

    var tempo: String
    var exerciseName: String
    var totalDuration: TimeInterval
}

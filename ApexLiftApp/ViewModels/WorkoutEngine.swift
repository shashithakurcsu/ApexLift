import Foundation
import SwiftData
import Combine

@Observable
class WorkoutEngine {
    // Current state
    var currentExerciseIndex: Int = 0
    var currentSet: Int = 1
    var isResting: Bool = false
    var restTimeRemaining: Int = 0
    var weight: String = ""
    var reps: String = ""

    // Session data
    var session: WorkoutSession?
    var workout: Workout
    var series: WorkoutSeries
    var exercises: [WorkoutExercise] = []

    // Timer
    private var restTimer: Timer?

    // Ghost data (last performance)
    var ghostWeight: Double?
    var ghostReps: Int?

    init(workout: Workout, series: WorkoutSeries) {
        self.workout = workout
        self.series = series
        self.exercises = workout.exercises?.sorted(by: { $0.orderIndex < $1.orderIndex }) ?? []
    }

    var currentExercise: WorkoutExercise? {
        guard currentExerciseIndex < exercises.count else { return nil }
        return exercises[currentExerciseIndex]
    }

    var currentExerciseName: String {
        currentExercise?.exercise?.name ?? "Unknown"
    }

    var currentTempo: String {
        currentExercise?.tempo ?? "2010"
    }

    var targetReps: Int {
        currentExercise?.reps ?? 0
    }

    var targetSets: Int {
        currentExercise?.sets ?? 0
    }

    var exerciseLabel: String {
        currentExercise?.exerciseLabel ?? ""
    }

    var restSeconds: Int {
        currentExercise?.restSeconds ?? 60
    }

    // MARK: - Session Management

    func startSession(modelContext: ModelContext) {
        let newSession = WorkoutSession()
        newSession.workout = workout
        modelContext.insert(newSession)
        self.session = newSession

        loadGhostData(modelContext: modelContext)
    }

    func loadGhostData(modelContext: ModelContext) {
        guard let currentEx = currentExercise,
              let exerciseId = currentEx.exercise?.id else { return }

        // Find the last completed set for this exercise
        // Simplified predicate to avoid compiler timeout
        let descriptor = FetchDescriptor<SetLog>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )

        // Fetch and filter manually
        if let logs = try? modelContext.fetch(descriptor) {
            let filteredLog = logs.first { log in
                log.isCompleted && log.workoutExercise?.exercise?.id == exerciseId
            }

            if let lastLog = filteredLog {
                ghostWeight = lastLog.weight
                ghostReps = lastLog.reps
            }
        }
    }

    // MARK: - Set Logging

    func logSet(modelContext: ModelContext) {
        guard let session = session,
              let currentEx = currentExercise,
              let weightValue = Double(weight),
              let repsValue = Int(reps) else {
            return
        }

        let setLog = SetLog(
            setNumber: currentSet,
            weight: weightValue,
            reps: repsValue,
            isCompleted: true
        )
        setLog.session = session
        setLog.workoutExercise = currentEx
        modelContext.insert(setLog)

        // Update session volume
        session.totalVolume += weightValue * Double(repsValue)

        // Start rest timer
        startRestTimer()

        // Check if we should advance
        if currentSet >= targetSets {
            advanceToNextExercise(modelContext: modelContext)
        } else {
            currentSet += 1
        }

        try? modelContext.save()
    }

    // MARK: - Exercise Navigation

    func advanceToNextExercise(modelContext: ModelContext) {
        let nextIndex = determineNextExerciseIndex()

        if nextIndex < exercises.count {
            currentExerciseIndex = nextIndex
            currentSet = 1
            weight = ""
            reps = ""
            loadGhostData(modelContext: modelContext)
        } else {
            // Workout complete
            completeSession(modelContext: modelContext)
        }
    }

    private func determineNextExerciseIndex() -> Int {
        guard let current = currentExercise else { return currentExerciseIndex + 1 }

        switch series.logicType {
        case .standard:
            // Simple progression: move to next exercise
            return currentExerciseIndex + 1

        case .superset:
            // Check if we're in a superset group
            if let groupNum = current.groupNumber {
                // Find next exercise in same group or move to next group
                let currentGroupExercises = exercises.filter { $0.groupNumber == groupNum }
                let currentPosInGroup = currentGroupExercises.firstIndex(where: { $0.id == current.id }) ?? 0

                if currentPosInGroup < currentGroupExercises.count - 1 {
                    // Move to next exercise in superset
                    let nextInGroup = currentGroupExercises[currentPosInGroup + 1]
                    return exercises.firstIndex(where: { $0.id == nextInGroup.id }) ?? (currentExerciseIndex + 1)
                } else {
                    // Loop back to first exercise in group
                    let firstInGroup = currentGroupExercises.first
                    return exercises.firstIndex(where: { $0.id == firstInGroup?.id }) ?? (currentExerciseIndex + 1)
                }
            } else {
                return currentExerciseIndex + 1
            }

        case .giantSet:
            // Circuit through A-B-C-D
            if let groupNum = current.groupNumber {
                let circuitExercises = exercises.filter { $0.groupNumber == groupNum && $0.isCircuit }
                let currentPosInCircuit = circuitExercises.firstIndex(where: { $0.id == current.id }) ?? 0

                if currentPosInCircuit < circuitExercises.count - 1 {
                    // Move to next in circuit
                    let nextInCircuit = circuitExercises[currentPosInCircuit + 1]
                    return exercises.firstIndex(where: { $0.id == nextInCircuit.id }) ?? (currentExerciseIndex + 1)
                } else {
                    // Loop back to first in circuit
                    let firstInCircuit = circuitExercises.first
                    return exercises.firstIndex(where: { $0.id == firstInCircuit?.id }) ?? (currentExerciseIndex + 1)
                }
            } else {
                return currentExerciseIndex + 1
            }

        case .finisher:
            // Superset logic but track "final move" separately
            if let groupNum = current.groupNumber {
                let groupExercises = exercises.filter { $0.groupNumber == groupNum }

                if groupExercises.count == 1 {
                    // This is a final move, go to next group
                    return currentExerciseIndex + 1
                } else {
                    // Superset logic
                    let currentPosInGroup = groupExercises.firstIndex(where: { $0.id == current.id }) ?? 0

                    if currentPosInGroup < groupExercises.count - 1 {
                        let nextInGroup = groupExercises[currentPosInGroup + 1]
                        return exercises.firstIndex(where: { $0.id == nextInGroup.id }) ?? (currentExerciseIndex + 1)
                    } else {
                        let firstInGroup = groupExercises.first
                        return exercises.firstIndex(where: { $0.id == firstInGroup?.id }) ?? (currentExerciseIndex + 1)
                    }
                }
            } else {
                return currentExerciseIndex + 1
            }
        }
    }

    // MARK: - Rest Timer

    func startRestTimer() {
        isResting = true
        restTimeRemaining = restSeconds

        restTimer?.invalidate()
        restTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }

            if self.restTimeRemaining > 0 {
                self.restTimeRemaining -= 1
            } else {
                self.stopRestTimer()
            }
        }
    }

    func stopRestTimer() {
        isResting = false
        restTimer?.invalidate()
        restTimer = nil
    }

    func skipRest() {
        stopRestTimer()
    }

    // MARK: - Session Completion

    func completeSession(modelContext: ModelContext) {
        guard let session = session else { return }

        session.isCompleted = true
        session.duration = Date().timeIntervalSince(session.timestamp)

        try? modelContext.save()
    }
}

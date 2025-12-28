import Foundation
import SwiftData

@Model
final class WorkoutSession {
    @Attribute(.unique) var id: UUID
    var timestamp: Date
    var duration: TimeInterval // Total workout duration in seconds
    var totalVolume: Double // Total weight lifted (reps × weight)
    var isCompleted: Bool

    @Relationship(deleteRule: .nullify) var workout: Workout?
    @Relationship(deleteRule: .cascade) var setLogs: [SetLog]?

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        duration: TimeInterval = 0,
        totalVolume: Double = 0,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.timestamp = timestamp
        self.duration = duration
        self.totalVolume = totalVolume
        self.isCompleted = isCompleted
    }
}

@Model
final class SetLog {
    @Attribute(.unique) var id: UUID
    var timestamp: Date
    var setNumber: Int
    var weight: Double
    var reps: Int
    var isCompleted: Bool
    var restTimeUsed: Int? // Actual rest time taken (seconds)

    @Relationship(deleteRule: .nullify) var session: WorkoutSession?
    @Relationship(deleteRule: .nullify) var workoutExercise: WorkoutExercise?

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        setNumber: Int,
        weight: Double,
        reps: Int,
        isCompleted: Bool = true,
        restTimeUsed: Int? = nil
    ) {
        self.id = id
        self.timestamp = timestamp
        self.setNumber = setNumber
        self.weight = weight
        self.reps = reps
        self.isCompleted = isCompleted
        self.restTimeUsed = restTimeUsed
    }
}

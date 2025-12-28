import Foundation
import SwiftData

enum SeriesType: String, Codable {
    case foundation = "Foundation"
    case giantSets = "Giant Sets"
    case finishers = "Finishers"
    case power = "Power"
    case density = "Density"
    case vShapeHypertrophy = "V-Shape Hypertrophy"
}

enum WorkoutLogicType: String, Codable {
    case standard // Simple sets with rest
    case superset // A-B pairing
    case giantSet // A-B-C-D circuit
    case finisher // A-B superset + final move
}

@Model
final class WorkoutSeries {
    @Attribute(.unique) var id: UUID
    var seriesNumber: Int // 1-6
    var title: String // "Foundation", "Giant Sets", etc.
    var seriesType: SeriesType
    var logicType: WorkoutLogicType
    var monthNumber: Int // 1-6

    // Rest timing logic
    var defaultRestSeconds: Int // Standard rest between sets
    var supersetRestSeconds: Int? // Rest between superset exercises
    var circuitRestSeconds: Int? // Rest after completing full circuit

    // Strategy description
    var strategyDescription: String
    var goal: String

    @Relationship(deleteRule: .cascade) var workouts: [Workout]?

    init(
        id: UUID = UUID(),
        seriesNumber: Int,
        title: String,
        seriesType: SeriesType,
        logicType: WorkoutLogicType,
        monthNumber: Int,
        defaultRestSeconds: Int,
        supersetRestSeconds: Int? = nil,
        circuitRestSeconds: Int? = nil,
        strategyDescription: String,
        goal: String
    ) {
        self.id = id
        self.seriesNumber = seriesNumber
        self.title = title
        self.seriesType = seriesType
        self.logicType = logicType
        self.monthNumber = monthNumber
        self.defaultRestSeconds = defaultRestSeconds
        self.supersetRestSeconds = supersetRestSeconds
        self.circuitRestSeconds = circuitRestSeconds
        self.strategyDescription = strategyDescription
        self.goal = goal
    }
}

@Model
final class Workout {
    @Attribute(.unique) var id: UUID
    var name: String // "Workout 1", "Legs Workout", etc.
    var workoutNumber: Int // 1, 2, 3 (for the 3 weekly workouts)

    @Relationship(deleteRule: .nullify) var series: WorkoutSeries?
    @Relationship(deleteRule: .cascade) var exercises: [WorkoutExercise]?

    init(
        id: UUID = UUID(),
        name: String,
        workoutNumber: Int
    ) {
        self.id = id
        self.name = name
        self.workoutNumber = workoutNumber
    }
}

@Model
final class WorkoutExercise {
    @Attribute(.unique) var id: UUID
    var orderIndex: Int // Position in workout (1, 2, 3...)
    var exerciseLabel: String // "1A", "1B", "2", "3", etc.
    var sets: Int
    var reps: Int
    var tempo: String
    var restSeconds: Int

    @Relationship(deleteRule: .nullify) var exercise: Exercise?
    @Relationship(deleteRule: .nullify) var workout: Workout?

    // Grouping for supersets/circuits
    var groupNumber: Int? // For 1A/1B, both have group=1
    var isCircuit: Bool // True for giant sets (A-B-C-D)

    init(
        id: UUID = UUID(),
        orderIndex: Int,
        exerciseLabel: String,
        sets: Int,
        reps: Int,
        tempo: String,
        restSeconds: Int,
        groupNumber: Int? = nil,
        isCircuit: Bool = false
    ) {
        self.id = id
        self.orderIndex = orderIndex
        self.exerciseLabel = exerciseLabel
        self.sets = sets
        self.reps = reps
        self.tempo = tempo
        self.restSeconds = restSeconds
        self.groupNumber = groupNumber
        self.isCircuit = isCircuit
    }
}

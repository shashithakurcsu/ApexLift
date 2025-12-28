import Foundation
import SwiftUI

/// Maps exercises to muscle groups and determines highlight intensity
struct MuscleMapper {
    /// Muscle groups in the body
    enum MuscleGroup: String, CaseIterable {
        // Upper Body
        case chest = "Chest"
        case upperChest = "Upper Chest"
        case lats = "Lats"
        case traps = "Traps"
        case rearDelts = "Rear Delts"
        case frontDelts = "Front Delts"
        case sideDelts = "Side Delts"
        case biceps = "Biceps"
        case triceps = "Triceps"
        case forearms = "Forearms"

        // Core
        case abs = "Abs"
        case obliques = "Obliques"
        case lowerBack = "Lower Back"

        // Lower Body
        case quads = "Quads"
        case hamstrings = "Hamstrings"
        case glutes = "Glutes"
        case calves = "Calves"
        case adductors = "Adductors"

        /// Get all muscles targeted by an exercise
        static func musclesFor(exercise: String, bodyMapFocus: [String]? = nil) -> [MuscleActivation] {
            let normalized = exercise.lowercased()
            var muscles: [MuscleActivation] = []

            // Use bodyMapFocus if available
            if let bodyMapFocus = bodyMapFocus, !bodyMapFocus.isEmpty {
                for focus in bodyMapFocus {
                    let focusNormalized = focus.lowercased()

                    if focusNormalized.contains("pec") || focusNormalized.contains("chest") {
                        muscles.append(MuscleActivation(muscle: .chest, intensity: .primary))
                        if focusNormalized.contains("upper") {
                            muscles.append(MuscleActivation(muscle: .upperChest, intensity: .primary))
                        }
                    } else if focusNormalized.contains("lat") {
                        muscles.append(MuscleActivation(muscle: .lats, intensity: .primary))
                    } else if focusNormalized.contains("quad") {
                        muscles.append(MuscleActivation(muscle: .quads, intensity: .primary))
                    } else if focusNormalized.contains("hamstring") {
                        muscles.append(MuscleActivation(muscle: .hamstrings, intensity: .primary))
                    } else if focusNormalized.contains("glute") {
                        muscles.append(MuscleActivation(muscle: .glutes, intensity: .primary))
                    } else if focusNormalized.contains("delt") || focusNormalized.contains("shoulder") {
                        if focusNormalized.contains("rear") {
                            muscles.append(MuscleActivation(muscle: .rearDelts, intensity: .primary))
                        } else if focusNormalized.contains("side") || focusNormalized.contains("lateral") {
                            muscles.append(MuscleActivation(muscle: .sideDelts, intensity: .primary))
                        } else {
                            muscles.append(MuscleActivation(muscle: .frontDelts, intensity: .primary))
                        }
                    } else if focusNormalized.contains("bicep") {
                        muscles.append(MuscleActivation(muscle: .biceps, intensity: .primary))
                    } else if focusNormalized.contains("tricep") {
                        muscles.append(MuscleActivation(muscle: .triceps, intensity: .primary))
                    } else if focusNormalized.contains("trap") {
                        muscles.append(MuscleActivation(muscle: .traps, intensity: .primary))
                    } else if focusNormalized.contains("abs") || focusNormalized.contains("core") {
                        muscles.append(MuscleActivation(muscle: .abs, intensity: .secondary))
                    } else if focusNormalized.contains("back") && !focusNormalized.contains("lower") {
                        muscles.append(MuscleActivation(muscle: .lats, intensity: .primary))
                        muscles.append(MuscleActivation(muscle: .traps, intensity: .secondary))
                    } else if focusNormalized.contains("lower back") {
                        muscles.append(MuscleActivation(muscle: .lowerBack, intensity: .primary))
                    }
                }

                if !muscles.isEmpty {
                    return muscles
                }
            }

            // Fallback to exercise name parsing
            if normalized.contains("squat") {
                muscles = [
                    MuscleActivation(muscle: .quads, intensity: .primary),
                    MuscleActivation(muscle: .glutes, intensity: .primary),
                    MuscleActivation(muscle: .hamstrings, intensity: .secondary),
                    MuscleActivation(muscle: .abs, intensity: .secondary)
                ]
            } else if normalized.contains("deadlift") {
                muscles = [
                    MuscleActivation(muscle: .hamstrings, intensity: .primary),
                    MuscleActivation(muscle: .glutes, intensity: .primary),
                    MuscleActivation(muscle: .lowerBack, intensity: .primary),
                    MuscleActivation(muscle: .lats, intensity: .secondary),
                    MuscleActivation(muscle: .traps, intensity: .secondary)
                ]
            } else if normalized.contains("bench press") {
                muscles = [
                    MuscleActivation(muscle: .chest, intensity: .primary),
                    MuscleActivation(muscle: .triceps, intensity: .secondary),
                    MuscleActivation(muscle: .frontDelts, intensity: .secondary)
                ]
            } else if normalized.contains("incline") && normalized.contains("press") {
                muscles = [
                    MuscleActivation(muscle: .upperChest, intensity: .primary),
                    MuscleActivation(muscle: .chest, intensity: .secondary),
                    MuscleActivation(muscle: .frontDelts, intensity: .secondary)
                ]
            } else if normalized.contains("overhead press") || normalized.contains("shoulder press") {
                muscles = [
                    MuscleActivation(muscle: .frontDelts, intensity: .primary),
                    MuscleActivation(muscle: .sideDelts, intensity: .secondary),
                    MuscleActivation(muscle: .triceps, intensity: .secondary)
                ]
            } else if normalized.contains("lateral raise") {
                muscles = [
                    MuscleActivation(muscle: .sideDelts, intensity: .primary)
                ]
            } else if normalized.contains("pull-up") || normalized.contains("chin-up") {
                muscles = [
                    MuscleActivation(muscle: .lats, intensity: .primary),
                    MuscleActivation(muscle: .biceps, intensity: .secondary),
                    MuscleActivation(muscle: .traps, intensity: .secondary)
                ]
            } else if normalized.contains("row") {
                muscles = [
                    MuscleActivation(muscle: .lats, intensity: .primary),
                    MuscleActivation(muscle: .traps, intensity: .secondary),
                    MuscleActivation(muscle: .biceps, intensity: .secondary)
                ]
            } else if normalized.contains("lat pulldown") {
                muscles = [
                    MuscleActivation(muscle: .lats, intensity: .primary),
                    MuscleActivation(muscle: .biceps, intensity: .secondary)
                ]
            } else if normalized.contains("leg extension") {
                muscles = [
                    MuscleActivation(muscle: .quads, intensity: .primary)
                ]
            } else if normalized.contains("leg curl") || normalized.contains("hamstring curl") {
                muscles = [
                    MuscleActivation(muscle: .hamstrings, intensity: .primary)
                ]
            } else if normalized.contains("leg press") {
                muscles = [
                    MuscleActivation(muscle: .quads, intensity: .primary),
                    MuscleActivation(muscle: .glutes, intensity: .secondary)
                ]
            } else if normalized.contains("lunge") {
                muscles = [
                    MuscleActivation(muscle: .quads, intensity: .primary),
                    MuscleActivation(muscle: .glutes, intensity: .secondary)
                ]
            } else if normalized.contains("curl") && !normalized.contains("leg") {
                muscles = [
                    MuscleActivation(muscle: .biceps, intensity: .primary)
                ]
            } else if normalized.contains("tricep") || (normalized.contains("extension") && normalized.contains("tricep")) {
                muscles = [
                    MuscleActivation(muscle: .triceps, intensity: .primary)
                ]
            } else if normalized.contains("dip") {
                muscles = [
                    MuscleActivation(muscle: .triceps, intensity: .primary),
                    MuscleActivation(muscle: .chest, intensity: .secondary)
                ]
            } else if normalized.contains("flye") || normalized.contains("fly") {
                if normalized.contains("reverse") || normalized.contains("rear") {
                    muscles = [
                        MuscleActivation(muscle: .rearDelts, intensity: .primary),
                        MuscleActivation(muscle: .traps, intensity: .secondary)
                    ]
                } else {
                    muscles = [
                        MuscleActivation(muscle: .chest, intensity: .primary)
                    ]
                }
            }

            return muscles.isEmpty ? [MuscleActivation(muscle: .abs, intensity: .secondary)] : muscles
        }

        /// Amplify specific muscle groups for V-Shape series (Month 6)
        static func amplifyForVShape(_ activations: [MuscleActivation]) -> [MuscleActivation] {
            return activations.map { activation in
                if activation.muscle == .lats || activation.muscle == .sideDelts {
                    return MuscleActivation(muscle: activation.muscle, intensity: .vShapeAmplified)
                } else {
                    return activation
                }
            }
        }
    }

    /// Muscle activation intensity
    enum ActivationIntensity: Double {
        case primary = 1.0           // Full glow
        case secondary = 0.6         // Medium glow
        case tertiary = 0.3          // Faint glow
        case vShapeAmplified = 1.5   // Extra bright for V-Shape series

        var color: Color {
            Color(hex: "#FFBF00").opacity(rawValue)
        }

        var glowRadius: CGFloat {
            switch self {
            case .primary: return 20
            case .secondary: return 12
            case .tertiary: return 6
            case .vShapeAmplified: return 30
            }
        }
    }

    /// Represents an activated muscle with intensity
    struct MuscleActivation {
        let muscle: MuscleGroup
        let intensity: ActivationIntensity
    }

    /// Get muscle activations for a workout exercise
    static func muscleActivations(
        for exercise: WorkoutExercise,
        isVShapeSeries: Bool = false
    ) -> [MuscleActivation] {
        guard let exerciseName = exercise.exercise?.name else {
            return []
        }

        let bodyMapFocus = exercise.exercise?.bodyMapFocus
        var activations = MuscleGroup.musclesFor(exercise: exerciseName, bodyMapFocus: bodyMapFocus)

        if isVShapeSeries {
            activations = MuscleGroup.amplifyForVShape(activations)
        }

        return activations
    }
}

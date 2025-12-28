import Foundation

/// Parses tempo notation (e.g., "2010", "20X0", "2XX0") into discrete phases
struct TempoParser {
    /// Represents the four phases of a rep
    struct TempoPhases {
        let eccentric: TimeInterval      // Lowering phase (1st digit)
        let bottomPause: TimeInterval    // Pause at bottom (2nd digit)
        let concentric: TimeInterval     // Lifting phase (3rd digit)
        let topPause: TimeInterval       // Pause at top (4th digit)

        var totalDuration: TimeInterval {
            eccentric + bottomPause + concentric + topPause
        }

        /// Returns the phase at a given progress (0.0 to 1.0)
        func phaseAt(progress: Double) -> RepPhase {
            let elapsed = progress * totalDuration

            if elapsed < eccentric {
                return .eccentric(progress: elapsed / eccentric)
            } else if elapsed < eccentric + bottomPause {
                return .bottomPause(progress: (elapsed - eccentric) / max(bottomPause, 0.001))
            } else if elapsed < eccentric + bottomPause + concentric {
                return .concentric(progress: (elapsed - eccentric - bottomPause) / concentric)
            } else {
                return .topPause(progress: (elapsed - eccentric - bottomPause - concentric) / max(topPause, 0.001))
            }
        }
    }

    enum RepPhase {
        case eccentric(progress: Double)    // 0.0 to 1.0 within this phase
        case bottomPause(progress: Double)
        case concentric(progress: Double)
        case topPause(progress: Double)

        var name: String {
            switch self {
            case .eccentric: return "Eccentric"
            case .bottomPause: return "Bottom Pause"
            case .concentric: return "Concentric"
            case .topPause: return "Top Pause"
            }
        }

        /// Returns the overall position in the movement (0.0 = start, 1.0 = end)
        var movementPosition: Double {
            switch self {
            case .eccentric(let progress):
                return progress  // Moving from 0 to 1
            case .bottomPause:
                return 1.0  // At bottom
            case .concentric(let progress):
                return 1.0 - progress  // Moving from 1 back to 0
            case .topPause:
                return 0.0  // At top
            }
        }
    }

    /// Parse tempo notation into phases
    /// - Parameter tempo: 4-character tempo string (e.g., "2010", "20X0", "2XX0")
    /// - Returns: TempoPhases with durations in seconds
    static func parse(_ tempo: String) -> TempoPhases {
        let normalized = tempo.uppercased()
        guard normalized.count == 4 else {
            print("⚠️ Invalid tempo '\(tempo)' - using default 2010")
            return TempoPhases(eccentric: 2.0, bottomPause: 0.0, concentric: 1.0, topPause: 0.0)
        }

        let eccentric = parseDigit(normalized[0])
        let bottomPause = parseDigit(normalized[1])
        let concentric = parseDigit(normalized[2])
        let topPause = parseDigit(normalized[3])

        return TempoPhases(
            eccentric: eccentric,
            bottomPause: bottomPause,
            concentric: concentric,
            topPause: topPause
        )
    }

    /// Parse a single tempo digit
    private static func parseDigit(_ char: Character) -> TimeInterval {
        switch char {
        case "0": return 0.0
        case "1": return 1.0
        case "2": return 2.0
        case "3": return 3.0
        case "4": return 4.0
        case "5": return 5.0
        case "6": return 6.0
        case "7": return 7.0
        case "X": return 0.5  // Explosive = fast (0.5 seconds)
        default:
            print("⚠️ Unknown tempo character '\(char)' - using 1.0")
            return 1.0
        }
    }
}

// String subscript helper
private extension String {
    subscript(offset: Int) -> Character {
        self[index(startIndex, offsetBy: offset)]
    }
}

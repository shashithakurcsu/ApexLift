import Foundation
import SwiftUI
import Combine

/// Drives tempo-synchronized animations at 120Hz for ProMotion displays
@Observable
class TempoAnimationEngine {
    // Animation state
    var isAnimating: Bool = false
    var currentPhase: TempoParser.RepPhase = .topPause(progress: 0.0)
    var movementProgress: Double = 0.0  // 0.0 = top, 1.0 = bottom
    var repCount: Int = 0

    // Tempo configuration
    private var tempoPhases: TempoParser.TempoPhases
    private var targetReps: Int

    // Timing
    private var startTime: Date?
    private var displayLink: CADisplayLink?
    private var lastUpdateTime: CFTimeInterval = 0

    // Haptic feedback
    private let hapticGenerator = UIImpactFeedbackGenerator(style: .medium)

    init(tempo: String, targetReps: Int = 1) {
        self.tempoPhases = TempoParser.parse(tempo)
        self.targetReps = targetReps
        self.hapticGenerator.prepare()
    }

    // MARK: - Public API

    /// Start the tempo animation
    func start() {
        guard !isAnimating else { return }

        isAnimating = true
        repCount = 0
        startTime = Date()
        lastUpdateTime = CACurrentMediaTime()

        // Create display link for 120Hz updates
        displayLink = CADisplayLink(target: self, selector: #selector(update))
        displayLink?.preferredFrameRateRange = CAFrameRateRange(
            minimum: 120,
            maximum: 120,
            preferred: 120
        )
        displayLink?.add(to: .main, forMode: .common)

        print("🎬 Tempo animation started: \(tempoPhases.totalDuration)s per rep, \(targetReps) reps")
    }

    /// Stop the tempo animation
    func stop() {
        displayLink?.invalidate()
        displayLink = nil
        isAnimating = false
        startTime = nil

        print("⏹️ Tempo animation stopped at rep \(repCount)")
    }

    /// Reset to initial state
    func reset() {
        stop()
        repCount = 0
        movementProgress = 0.0
        currentPhase = .topPause(progress: 0.0)
    }

    // MARK: - Private Methods

    @objc private func update(displayLink: CADisplayLink) {
        guard let startTime = startTime else { return }

        let currentTime = CACurrentMediaTime()
        _ = currentTime - lastUpdateTime  // deltaTime - available for future use
        lastUpdateTime = currentTime

        // Calculate elapsed time in current rep
        let totalElapsed = Date().timeIntervalSince(startTime)
        let repDuration = tempoPhases.totalDuration
        let currentRepElapsed = totalElapsed.truncatingRemainder(dividingBy: repDuration)

        // Calculate progress (0.0 to 1.0) within current rep
        let progress = min(currentRepElapsed / repDuration, 1.0)

        // Get current phase
        let previousPhase = currentPhase
        currentPhase = tempoPhases.phaseAt(progress: progress)

        // Update movement position
        movementProgress = currentPhase.movementPosition

        // Trigger haptics on phase transitions
        if !isSamePhaseType(previousPhase, currentPhase) {
            triggerHapticForPhase(currentPhase)
        }

        // Check if we completed a rep
        let completedReps = Int(totalElapsed / repDuration)
        if completedReps > repCount {
            repCount = completedReps
            onRepComplete()

            // Stop if we've hit target reps
            if repCount >= targetReps && targetReps > 0 {
                stop()
            }
        }
    }

    private func isSamePhaseType(_ p1: TempoParser.RepPhase, _ p2: TempoParser.RepPhase) -> Bool {
        switch (p1, p2) {
        case (.eccentric, .eccentric): return true
        case (.bottomPause, .bottomPause): return true
        case (.concentric, .concentric): return true
        case (.topPause, .topPause): return true
        default: return false
        }
    }

    private func triggerHapticForPhase(_ phase: TempoParser.RepPhase) {
        switch phase {
        case .eccentric:
            hapticGenerator.impactOccurred(intensity: 0.5)
        case .bottomPause:
            hapticGenerator.impactOccurred(intensity: 1.0)
        case .concentric:
            hapticGenerator.impactOccurred(intensity: 0.7)
        case .topPause:
            hapticGenerator.impactOccurred(intensity: 0.3)
        }
    }

    private func onRepComplete() {
        print("✅ Rep \(repCount) completed")
        hapticGenerator.impactOccurred(intensity: 1.0)
    }

    deinit {
        stop()
    }
}

// MARK: - Convenience Initializers

extension TempoAnimationEngine {
    /// Create engine for continuous demo (infinite reps)
    static func demo(tempo: String) -> TempoAnimationEngine {
        TempoAnimationEngine(tempo: tempo, targetReps: 0)
    }

    /// Create engine for a specific workout exercise
    static func forExercise(_ exercise: WorkoutExercise) -> TempoAnimationEngine {
        TempoAnimationEngine(tempo: exercise.tempo, targetReps: exercise.sets * exercise.reps)
    }
}

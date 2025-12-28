import Foundation
import SwiftUI
import ARKit
import Vision
import CoreHaptics
import Combine

/// AR-based form coaching using LiDAR and body pose detection
@Observable
class ARFormCoach {
    // AR Session
    var arSession: ARSession?
    var isSessionRunning: Bool = false

    // Body tracking
    var detectedPose: VNHumanBodyPoseObservation?
    var skeletonPoints: [VNHumanBodyPoseObservation.JointName: CGPoint] = [:]

    // Form analysis
    var formFeedback: [FormFeedback] = []
    var currentDepth: Double? = nil  // Squat/deadlift depth
    var barPath: [CGPoint] = []      // Tracked bar path for compound lifts

    // Feedback history
    var feedbackHistory: [TimestampedFeedback] = []
    var currentRep: Int = 0
    var totalRepsAnalyzed: Int = 0

    // Rep detection
    private var isInBottomPosition: Bool = false
    private var previousDepth: Double? = nil

    // Exercise context
    var exerciseName: String = ""
    var isCompoundLift: Bool = false

    // Haptic engine
    private var hapticEngine: CHHapticEngine?
    private let visionQueue = DispatchQueue(label: "com.apexlift.vision")

    // Vision requests
    private var bodyPoseRequest: VNDetectHumanBodyPoseRequest

    init() {
        // Initialize body pose request
        let request = VNDetectHumanBodyPoseRequest()
        request.revision = VNDetectHumanBodyPoseRequestRevision1
        self.bodyPoseRequest = request

        setupHapticEngine()
    }

    // MARK: - Session Management

    func startSession(for exercise: WorkoutExercise) {
        guard ARWorldTrackingConfiguration.isSupported else {
            print("⚠️ AR not supported on this device")
            return
        }

        exerciseName = exercise.exercise?.name ?? ""
        isCompoundLift = isCompound(exerciseName)

        let configuration = ARWorldTrackingConfiguration()

        // Use basic configuration - body detection via Vision framework
        // Don't request frame semantics that might not be supported
        configuration.planeDetection = [.horizontal]

        print("🎥 Starting AR with basic configuration (Vision-based body tracking)")

        arSession = ARSession()
        arSession?.run(configuration)
        isSessionRunning = true

        print("🎥 AR Form Coach started for: \(exerciseName)")
    }

    func stopSession() {
        arSession?.pause()
        isSessionRunning = false
        print("⏹️ AR Form Coach stopped")
    }

    // MARK: - Frame Processing

    func processFrame(_ frame: ARFrame) {
        visionQueue.async { [weak self] in
            guard let self = self else { return }

            // Run body pose detection
            self.detectBodyPose(in: frame)

            // Analyze form
            if !self.skeletonPoints.isEmpty {
                self.analyzeForm()
            }
        }
    }

    // MARK: - Body Pose Detection

    private func detectBodyPose(in frame: ARFrame) {
        let pixelBuffer = frame.capturedImage

        let handler = VNImageRequestHandler(
            cvPixelBuffer: pixelBuffer,
            orientation: .right,
            options: [:]
        )

        do {
            try handler.perform([bodyPoseRequest])

            if let observation = bodyPoseRequest.results?.first {
                DispatchQueue.main.async {
                    self.detectedPose = observation
                    self.extractSkeletonPoints(from: observation)
                }
            }
        } catch {
            print("⚠️ Body pose detection failed: \(error)")
        }
    }

    private func extractSkeletonPoints(from observation: VNHumanBodyPoseObservation) {
        let joints: [VNHumanBodyPoseObservation.JointName] = [
            .nose, .neck,
            .rightShoulder, .rightElbow, .rightWrist,
            .leftShoulder, .leftElbow, .leftWrist,
            .rightHip, .rightKnee, .rightAnkle,
            .leftHip, .leftKnee, .leftAnkle,
            .root
        ]

        var points: [VNHumanBodyPoseObservation.JointName: CGPoint] = [:]

        for joint in joints {
            if let point = try? observation.recognizedPoint(joint),
               point.confidence > 0.3 {
                points[joint] = CGPoint(x: point.location.x, y: 1.0 - point.location.y)
            }
        }

        skeletonPoints = points
    }

    // MARK: - Form Analysis

    private func analyzeForm() {
        var newFeedback: [FormFeedback] = []

        if isCompoundLift {
            // Analyze compound lift form
            switch exerciseName.lowercased() {
            case let name where name.contains("squat"):
                newFeedback.append(contentsOf: analyzeSquatForm())
            case let name where name.contains("deadlift"):
                newFeedback.append(contentsOf: analyzeDeadliftForm())
            case let name where name.contains("bench press"):
                newFeedback.append(contentsOf: analyzeBenchPressForm())
            case let name where name.contains("overhead press"):
                newFeedback.append(contentsOf: analyzeOverheadPressForm())
            default:
                break
            }
        }

        // Update feedback on main thread
        DispatchQueue.main.async {
            self.formFeedback = newFeedback

            // Record feedback to history
            for feedback in newFeedback {
                let timestamped = TimestampedFeedback(
                    feedback: feedback,
                    timestamp: Date(),
                    repNumber: self.currentRep
                )
                self.feedbackHistory.append(timestamped)
            }

            // Trigger haptics for critical feedback
            for feedback in newFeedback where feedback.severity == .critical {
                self.triggerCorrectionHaptic()
            }
        }
    }

    // MARK: - Exercise-Specific Analysis

    private func analyzeSquatForm() -> [FormFeedback] {
        var feedback: [FormFeedback] = []

        guard let leftHip = skeletonPoints[.leftHip],
              let rightHip = skeletonPoints[.rightHip],
              let leftKnee = skeletonPoints[.leftKnee],
              let rightKnee = skeletonPoints[.rightKnee],
              let leftAnkle = skeletonPoints[.leftAnkle],
              let rightAnkle = skeletonPoints[.rightAnkle] else {
            return feedback
        }

        // Calculate hip height relative to knees
        let avgHipY = (leftHip.y + rightHip.y) / 2
        let avgKneeY = (leftKnee.y + rightKnee.y) / 2
        let avgAnkleY = (leftAnkle.y + rightAnkle.y) / 2

        // Check depth (hips should go below knees for proper depth)
        let hipKneeDiff = avgHipY - avgKneeY
        let kneeAnkleDiff = avgKneeY - avgAnkleY

        if kneeAnkleDiff > 0 {  // In squat position
            let depthRatio = hipKneeDiff / kneeAnkleDiff

            currentDepth = depthRatio

            // Rep detection: detect bottom position and return to top
            if depthRatio < 0.0 && !isInBottomPosition {
                // Just entered bottom position
                isInBottomPosition = true
            } else if depthRatio > 0.3 && isInBottomPosition {
                // Returned to standing from bottom - rep complete!
                isInBottomPosition = false
                DispatchQueue.main.async {
                    self.incrementRep()
                }
            }

            if depthRatio > 0.2 {  // Hips above parallel
                feedback.append(FormFeedback(
                    type: .depth,
                    message: "Go deeper - hips should be below knee level",
                    severity: .warning
                ))
            } else if depthRatio > -0.1 && depthRatio <= 0.2 {  // At parallel
                feedback.append(FormFeedback(
                    type: .depth,
                    message: "Good depth - at parallel",
                    severity: .info
                ))
            } else {  // Below parallel
                feedback.append(FormFeedback(
                    type: .depth,
                    message: "Excellent depth!",
                    severity: .success
                ))
            }

            previousDepth = depthRatio
        }

        // Check knee alignment (knees shouldn't cave in)
        let kneeWidth = abs(leftKnee.x - rightKnee.x)
        let ankleWidth = abs(leftAnkle.x - rightAnkle.x)

        if kneeWidth < ankleWidth * 0.8 {
            feedback.append(FormFeedback(
                type: .alignment,
                message: "Knees caving in - push them out",
                severity: .critical
            ))
        }

        // Check vertical bar path (if we can detect shoulders)
        if let leftShoulder = skeletonPoints[.leftShoulder],
           let rightShoulder = skeletonPoints[.rightShoulder] {
            let shoulderMidX = (leftShoulder.x + rightShoulder.x) / 2
            let ankleMidX = (leftAnkle.x + rightAnkle.x) / 2

            if abs(shoulderMidX - ankleMidX) > 0.05 {
                feedback.append(FormFeedback(
                    type: .barPath,
                    message: "Bar drifting - keep it over mid-foot",
                    severity: .warning
                ))
            }
        }

        return feedback
    }

    private func analyzeDeadliftForm() -> [FormFeedback] {
        var feedback: [FormFeedback] = []

        guard let leftHip = skeletonPoints[.leftHip],
              let rightHip = skeletonPoints[.rightHip],
              let leftShoulder = skeletonPoints[.leftShoulder],
              let rightShoulder = skeletonPoints[.rightShoulder],
              let leftKnee = skeletonPoints[.leftKnee],
              let rightKnee = skeletonPoints[.rightKnee] else {
            return feedback
        }

        // Check back angle (should be relatively straight)
        let shoulderMidY = (leftShoulder.y + rightShoulder.y) / 2
        let hipMidY = (leftHip.y + rightHip.y) / 2
        let shoulderMidX = (leftShoulder.x + rightShoulder.x) / 2
        let hipMidX = (leftHip.x + rightHip.x) / 2

        let backAngle = atan2(shoulderMidY - hipMidY, shoulderMidX - hipMidX) * 180 / .pi

        if abs(backAngle) > 30 {
            feedback.append(FormFeedback(
                type: .alignment,
                message: "Keep back straight - avoid rounding",
                severity: .critical
            ))
        }

        // Check hips (shouldn't shoot up first)
        let kneeMidY = (leftKnee.y + rightKnee.y) / 2

        if hipMidY > shoulderMidY && hipMidY > kneeMidY {
            feedback.append(FormFeedback(
                type: .movement,
                message: "Hips and shoulders should rise together",
                severity: .warning
            ))
        }

        return feedback
    }

    private func analyzeBenchPressForm() -> [FormFeedback] {
        var feedback: [FormFeedback] = []

        guard let leftWrist = skeletonPoints[.leftWrist],
              let rightWrist = skeletonPoints[.rightWrist],
              let leftElbow = skeletonPoints[.leftElbow],
              let rightElbow = skeletonPoints[.rightElbow],
              let leftShoulder = skeletonPoints[.leftShoulder],
              let rightShoulder = skeletonPoints[.rightShoulder] else {
            return feedback
        }

        // Check elbow flare
        let elbowWidth = abs(leftElbow.x - rightElbow.x)
        let shoulderWidth = abs(leftShoulder.x - rightShoulder.x)

        if elbowWidth > shoulderWidth * 1.3 {
            feedback.append(FormFeedback(
                type: .alignment,
                message: "Elbows flaring too wide - tuck slightly",
                severity: .warning
            ))
        }

        // Check bar path (should be vertical)
        let wristMidX = (leftWrist.x + rightWrist.x) / 2
        let shoulderMidX = (leftShoulder.x + rightShoulder.x) / 2

        if abs(wristMidX - shoulderMidX) > 0.08 {
            feedback.append(FormFeedback(
                type: .barPath,
                message: "Bar path not vertical - control the descent",
                severity: .warning
            ))
        }

        return feedback
    }

    private func analyzeOverheadPressForm() -> [FormFeedback] {
        var feedback: [FormFeedback] = []

        guard let leftWrist = skeletonPoints[.leftWrist],
              let rightWrist = skeletonPoints[.rightWrist],
              let leftElbow = skeletonPoints[.leftElbow],
              let rightElbow = skeletonPoints[.rightElbow],
              let leftShoulder = skeletonPoints[.leftShoulder],
              let rightShoulder = skeletonPoints[.rightShoulder],
              let neck = skeletonPoints[.neck] else {
            return feedback
        }

        // Check lockout (wrists should be above head at top)
        let wristMidY = (leftWrist.y + rightWrist.y) / 2

        if wristMidY < neck.y + 0.2 {
            feedback.append(FormFeedback(
                type: .movement,
                message: "Full lockout - press until arms straight",
                severity: .warning
            ))
        }

        // Check elbow position
        let elbowMidY = (leftElbow.y + rightElbow.y) / 2
        let shoulderMidY = (leftShoulder.y + rightShoulder.y) / 2

        if elbowMidY < shoulderMidY {
            feedback.append(FormFeedback(
                type: .alignment,
                message: "Elbows too far back - keep them forward",
                severity: .warning
            ))
        }

        return feedback
    }

    // MARK: - Haptic Feedback

    private func setupHapticEngine() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            print("⚠️ Haptics not supported")
            return
        }

        do {
            hapticEngine = try CHHapticEngine()
            try hapticEngine?.start()
            print("✅ Haptic engine initialized")
        } catch {
            print("⚠️ Haptic engine failed: \(error)")
        }
    }

    func triggerCorrectionHaptic() {
        guard let engine = hapticEngine else { return }

        // Create sharp haptic pattern for form correction
        let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0)
        let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 1.0)

        let event = CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [intensity, sharpness],
            relativeTime: 0
        )

        do {
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            print("⚠️ Failed to play haptic: \(error)")
        }
    }

    // MARK: - Helper Methods

    private func isCompound(_ exerciseName: String) -> Bool {
        let normalized = exerciseName.lowercased()
        return normalized.contains("squat") ||
               normalized.contains("deadlift") ||
               normalized.contains("bench press") ||
               normalized.contains("overhead press") ||
               normalized.contains("row")
    }

    // MARK: - Feedback History Management

    /// Increment rep counter (call when bottom of movement detected)
    func incrementRep() {
        currentRep += 1
        totalRepsAnalyzed = currentRep
        print("📊 Rep \(currentRep) completed")
    }

    /// Clear feedback history (call when starting new set)
    func clearHistory() {
        feedbackHistory.removeAll()
        currentRep = 0
        totalRepsAnalyzed = 0
        print("🗑️ Feedback history cleared")
    }

    /// Get summary of feedback by severity
    func getFeedbackSummary() -> FeedbackSummary {
        let critical = feedbackHistory.filter { $0.feedback.severity == .critical }
        let warning = feedbackHistory.filter { $0.feedback.severity == .warning }
        let success = feedbackHistory.filter { $0.feedback.severity == .success }
        let info = feedbackHistory.filter { $0.feedback.severity == .info }

        return FeedbackSummary(
            totalReps: totalRepsAnalyzed,
            criticalCount: critical.count,
            warningCount: warning.count,
            successCount: success.count,
            infoCount: info.count,
            allFeedback: feedbackHistory
        )
    }
}

// MARK: - Form Feedback

struct FormFeedback: Identifiable {
    let id = UUID()
    let type: FeedbackType
    let message: String
    let severity: Severity

    enum FeedbackType {
        case depth
        case alignment
        case barPath
        case movement
    }

    enum Severity {
        case info
        case success
        case warning
        case critical

        var color: SwiftUI.Color {
            switch self {
            case .info: return .blue
            case .success: return .green
            case .warning: return .orange
            case .critical: return .red
            }
        }

        var icon: String {
            switch self {
            case .info: return "info.circle.fill"
            case .success: return "checkmark.circle.fill"
            case .warning: return "exclamationmark.triangle.fill"
            case .critical: return "xmark.octagon.fill"
            }
        }
    }
}

// MARK: - Timestamped Feedback

struct TimestampedFeedback: Identifiable {
    let id = UUID()
    let feedback: FormFeedback
    let timestamp: Date
    let repNumber: Int
}

// MARK: - Feedback Summary

struct FeedbackSummary {
    let totalReps: Int
    let criticalCount: Int
    let warningCount: Int
    let successCount: Int
    let infoCount: Int
    let allFeedback: [TimestampedFeedback]

    var hasIssues: Bool {
        criticalCount > 0 || warningCount > 0
    }

    var feedbackByRep: [Int: [TimestampedFeedback]] {
        Dictionary(grouping: allFeedback, by: { $0.repNumber })
    }
}

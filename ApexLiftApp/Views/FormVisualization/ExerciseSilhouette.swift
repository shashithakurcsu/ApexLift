import SwiftUI

/// Defines minimalist vector silhouettes for exercises
struct ExerciseSilhouette {
    let name: String
    let startPose: SilhouettePose
    let endPose: SilhouettePose

    /// Represents a human silhouette pose with joint positions
    struct SilhouettePose {
        // Head
        let head: CGPoint

        // Torso
        let shoulders: CGPoint
        let hips: CGPoint

        // Arms
        let leftShoulder: CGPoint
        let leftElbow: CGPoint
        let leftHand: CGPoint
        let rightShoulder: CGPoint
        let rightElbow: CGPoint
        let rightHand: CGPoint

        // Legs
        let leftHip: CGPoint
        let leftKnee: CGPoint
        let leftFoot: CGPoint
        let rightHip: CGPoint
        let rightKnee: CGPoint
        let rightFoot: CGPoint

        // Bar position (for barbell exercises)
        let barPosition: CGPoint?

        init(
            head: CGPoint,
            shoulders: CGPoint,
            hips: CGPoint,
            leftShoulder: CGPoint,
            leftElbow: CGPoint,
            leftHand: CGPoint,
            rightShoulder: CGPoint,
            rightElbow: CGPoint,
            rightHand: CGPoint,
            leftHip: CGPoint,
            leftKnee: CGPoint,
            leftFoot: CGPoint,
            rightHip: CGPoint,
            rightKnee: CGPoint,
            rightFoot: CGPoint,
            barPosition: CGPoint? = nil
        ) {
            self.head = head
            self.shoulders = shoulders
            self.hips = hips
            self.leftShoulder = leftShoulder
            self.leftElbow = leftElbow
            self.leftHand = leftHand
            self.rightShoulder = rightShoulder
            self.rightElbow = rightElbow
            self.rightHand = rightHand
            self.leftHip = leftHip
            self.leftKnee = leftKnee
            self.leftFoot = leftFoot
            self.rightHip = rightHip
            self.rightKnee = rightKnee
            self.rightFoot = rightFoot
            self.barPosition = barPosition
        }

        /// Interpolate between two poses
        func interpolated(to other: SilhouettePose, progress: Double) -> SilhouettePose {
            SilhouettePose(
                head: head.interpolated(to: other.head, progress: progress),
                shoulders: shoulders.interpolated(to: other.shoulders, progress: progress),
                hips: hips.interpolated(to: other.hips, progress: progress),
                leftShoulder: leftShoulder.interpolated(to: other.leftShoulder, progress: progress),
                leftElbow: leftElbow.interpolated(to: other.leftElbow, progress: progress),
                leftHand: leftHand.interpolated(to: other.leftHand, progress: progress),
                rightShoulder: rightShoulder.interpolated(to: other.rightShoulder, progress: progress),
                rightElbow: rightElbow.interpolated(to: other.rightElbow, progress: progress),
                rightHand: rightHand.interpolated(to: other.rightHand, progress: progress),
                leftHip: leftHip.interpolated(to: other.leftHip, progress: progress),
                leftKnee: leftKnee.interpolated(to: other.leftKnee, progress: progress),
                leftFoot: leftFoot.interpolated(to: other.leftFoot, progress: progress),
                rightHip: rightHip.interpolated(to: other.rightHip, progress: progress),
                rightKnee: rightKnee.interpolated(to: other.rightKnee, progress: progress),
                rightFoot: rightFoot.interpolated(to: other.rightFoot, progress: progress),
                barPosition: barPosition?.interpolated(to: other.barPosition ?? barPosition!, progress: progress)
            )
        }
    }
}

// MARK: - Exercise Library

extension ExerciseSilhouette {
    /// Get silhouette for an exercise by name
    static func forExercise(named exerciseName: String) -> ExerciseSilhouette {
        let normalized = exerciseName.lowercased()

        if normalized.contains("squat") && !normalized.contains("jump") {
            return squat
        } else if normalized.contains("deadlift") {
            return deadlift
        } else if normalized.contains("bench press") {
            return benchPress
        } else if normalized.contains("overhead press") || normalized.contains("push press") {
            return overheadPress
        } else if normalized.contains("pull-up") || normalized.contains("chin-up") {
            return pullUp
        } else if normalized.contains("row") && normalized.contains("bent") {
            return bentOverRow
        } else if normalized.contains("lunge") {
            return lunge
        } else if normalized.contains("lat pulldown") {
            return latPulldown
        } else {
            // Generic standing pose
            return standing
        }
    }

    // MARK: - Squat Silhouette

    static let squat = ExerciseSilhouette(
        name: "Squat",
        startPose: SilhouettePose(
            head: CGPoint(x: 200, y: 50),
            shoulders: CGPoint(x: 200, y: 100),
            hips: CGPoint(x: 200, y: 200),
            leftShoulder: CGPoint(x: 175, y: 100),
            leftElbow: CGPoint(x: 170, y: 150),
            leftHand: CGPoint(x: 165, y: 120),
            rightShoulder: CGPoint(x: 225, y: 100),
            rightElbow: CGPoint(x: 230, y: 150),
            rightHand: CGPoint(x: 235, y: 120),
            leftHip: CGPoint(x: 185, y: 200),
            leftKnee: CGPoint(x: 180, y: 280),
            leftFoot: CGPoint(x: 175, y: 350),
            rightHip: CGPoint(x: 215, y: 200),
            rightKnee: CGPoint(x: 220, y: 280),
            rightFoot: CGPoint(x: 225, y: 350),
            barPosition: CGPoint(x: 200, y: 110)
        ),
        endPose: SilhouettePose(
            head: CGPoint(x: 200, y: 150),
            shoulders: CGPoint(x: 200, y: 200),
            hips: CGPoint(x: 200, y: 280),
            leftShoulder: CGPoint(x: 175, y: 200),
            leftElbow: CGPoint(x: 165, y: 240),
            leftHand: CGPoint(x: 160, y: 210),
            rightShoulder: CGPoint(x: 225, y: 200),
            rightElbow: CGPoint(x: 235, y: 240),
            rightHand: CGPoint(x: 240, y: 210),
            leftHip: CGPoint(x: 185, y: 280),
            leftKnee: CGPoint(x: 175, y: 320),
            leftFoot: CGPoint(x: 175, y: 350),
            rightHip: CGPoint(x: 215, y: 280),
            rightKnee: CGPoint(x: 225, y: 320),
            rightFoot: CGPoint(x: 225, y: 350),
            barPosition: CGPoint(x: 200, y: 210)
        )
    )

    // MARK: - Deadlift Silhouette

    static let deadlift = ExerciseSilhouette(
        name: "Deadlift",
        startPose: SilhouettePose(
            head: CGPoint(x: 200, y: 150),
            shoulders: CGPoint(x: 200, y: 200),
            hips: CGPoint(x: 200, y: 260),
            leftShoulder: CGPoint(x: 175, y: 200),
            leftElbow: CGPoint(x: 170, y: 250),
            leftHand: CGPoint(x: 175, y: 310),
            rightShoulder: CGPoint(x: 225, y: 200),
            rightElbow: CGPoint(x: 230, y: 250),
            rightHand: CGPoint(x: 225, y: 310),
            leftHip: CGPoint(x: 185, y: 260),
            leftKnee: CGPoint(x: 180, y: 300),
            leftFoot: CGPoint(x: 175, y: 350),
            rightHip: CGPoint(x: 215, y: 260),
            rightKnee: CGPoint(x: 220, y: 300),
            rightFoot: CGPoint(x: 225, y: 350),
            barPosition: CGPoint(x: 200, y: 320)
        ),
        endPose: SilhouettePose(
            head: CGPoint(x: 200, y: 50),
            shoulders: CGPoint(x: 200, y: 100),
            hips: CGPoint(x: 200, y: 200),
            leftShoulder: CGPoint(x: 175, y: 100),
            leftElbow: CGPoint(x: 170, y: 150),
            leftHand: CGPoint(x: 175, y: 220),
            rightShoulder: CGPoint(x: 225, y: 100),
            rightElbow: CGPoint(x: 230, y: 150),
            rightHand: CGPoint(x: 225, y: 220),
            leftHip: CGPoint(x: 185, y: 200),
            leftKnee: CGPoint(x: 180, y: 280),
            leftFoot: CGPoint(x: 175, y: 350),
            rightHip: CGPoint(x: 215, y: 200),
            rightKnee: CGPoint(x: 220, y: 280),
            rightFoot: CGPoint(x: 225, y: 350),
            barPosition: CGPoint(x: 200, y: 230)
        )
    )

    // MARK: - Bench Press Silhouette

    static let benchPress = ExerciseSilhouette(
        name: "Bench Press",
        startPose: SilhouettePose(
            head: CGPoint(x: 100, y: 200),
            shoulders: CGPoint(x: 150, y: 200),
            hips: CGPoint(x: 250, y: 200),
            leftShoulder: CGPoint(x: 150, y: 185),
            leftElbow: CGPoint(x: 150, y: 150),
            leftHand: CGPoint(x: 130, y: 120),
            rightShoulder: CGPoint(x: 150, y: 215),
            rightElbow: CGPoint(x: 150, y: 250),
            rightHand: CGPoint(x: 130, y: 280),
            leftHip: CGPoint(x: 250, y: 190),
            leftKnee: CGPoint(x: 280, y: 210),
            leftFoot: CGPoint(x: 310, y: 240),
            rightHip: CGPoint(x: 250, y: 210),
            rightKnee: CGPoint(x: 280, y: 190),
            rightFoot: CGPoint(x: 310, y: 160),
            barPosition: CGPoint(x: 120, y: 200)
        ),
        endPose: SilhouettePose(
            head: CGPoint(x: 100, y: 200),
            shoulders: CGPoint(x: 150, y: 200),
            hips: CGPoint(x: 250, y: 200),
            leftShoulder: CGPoint(x: 150, y: 185),
            leftElbow: CGPoint(x: 120, y: 185),
            leftHand: CGPoint(x: 80, y: 185),
            rightShoulder: CGPoint(x: 150, y: 215),
            rightElbow: CGPoint(x: 120, y: 215),
            rightHand: CGPoint(x: 80, y: 215),
            leftHip: CGPoint(x: 250, y: 190),
            leftKnee: CGPoint(x: 280, y: 210),
            leftFoot: CGPoint(x: 310, y: 240),
            rightHip: CGPoint(x: 250, y: 210),
            rightKnee: CGPoint(x: 280, y: 190),
            rightFoot: CGPoint(x: 310, y: 160),
            barPosition: CGPoint(x: 70, y: 200)
        )
    )

    // MARK: - Overhead Press Silhouette

    static let overheadPress = ExerciseSilhouette(
        name: "Overhead Press",
        startPose: SilhouettePose(
            head: CGPoint(x: 200, y: 50),
            shoulders: CGPoint(x: 200, y: 100),
            hips: CGPoint(x: 200, y: 200),
            leftShoulder: CGPoint(x: 175, y: 100),
            leftElbow: CGPoint(x: 165, y: 140),
            leftHand: CGPoint(x: 175, y: 110),
            rightShoulder: CGPoint(x: 225, y: 100),
            rightElbow: CGPoint(x: 235, y: 140),
            rightHand: CGPoint(x: 225, y: 110),
            leftHip: CGPoint(x: 185, y: 200),
            leftKnee: CGPoint(x: 180, y: 280),
            leftFoot: CGPoint(x: 175, y: 350),
            rightHip: CGPoint(x: 215, y: 200),
            rightKnee: CGPoint(x: 220, y: 280),
            rightFoot: CGPoint(x: 225, y: 350),
            barPosition: CGPoint(x: 200, y: 115)
        ),
        endPose: SilhouettePose(
            head: CGPoint(x: 200, y: 50),
            shoulders: CGPoint(x: 200, y: 100),
            hips: CGPoint(x: 200, y: 200),
            leftShoulder: CGPoint(x: 175, y: 100),
            leftElbow: CGPoint(x: 170, y: 60),
            leftHand: CGPoint(x: 175, y: 30),
            rightShoulder: CGPoint(x: 225, y: 100),
            rightElbow: CGPoint(x: 230, y: 60),
            rightHand: CGPoint(x: 225, y: 30),
            leftHip: CGPoint(x: 185, y: 200),
            leftKnee: CGPoint(x: 180, y: 280),
            leftFoot: CGPoint(x: 175, y: 350),
            rightHip: CGPoint(x: 215, y: 200),
            rightKnee: CGPoint(x: 220, y: 280),
            rightFoot: CGPoint(x: 225, y: 350),
            barPosition: CGPoint(x: 200, y: 25)
        )
    )

    // MARK: - Pull-up Silhouette

    static let pullUp = ExerciseSilhouette(
        name: "Pull-up",
        startPose: SilhouettePose(
            head: CGPoint(x: 200, y: 100),
            shoulders: CGPoint(x: 200, y: 150),
            hips: CGPoint(x: 200, y: 250),
            leftShoulder: CGPoint(x: 175, y: 150),
            leftElbow: CGPoint(x: 165, y: 100),
            leftHand: CGPoint(x: 160, y: 50),
            rightShoulder: CGPoint(x: 225, y: 150),
            rightElbow: CGPoint(x: 235, y: 100),
            rightHand: CGPoint(x: 240, y: 50),
            leftHip: CGPoint(x: 185, y: 250),
            leftKnee: CGPoint(x: 180, y: 310),
            leftFoot: CGPoint(x: 175, y: 350),
            rightHip: CGPoint(x: 215, y: 250),
            rightKnee: CGPoint(x: 220, y: 310),
            rightFoot: CGPoint(x: 225, y: 350),
            barPosition: CGPoint(x: 200, y: 45)
        ),
        endPose: SilhouettePose(
            head: CGPoint(x: 200, y: 50),
            shoulders: CGPoint(x: 200, y: 90),
            hips: CGPoint(x: 200, y: 180),
            leftShoulder: CGPoint(x: 175, y: 90),
            leftElbow: CGPoint(x: 170, y: 70),
            leftHand: CGPoint(x: 160, y: 50),
            rightShoulder: CGPoint(x: 225, y: 90),
            rightElbow: CGPoint(x: 230, y: 70),
            rightHand: CGPoint(x: 240, y: 50),
            leftHip: CGPoint(x: 185, y: 180),
            leftKnee: CGPoint(x: 180, y: 240),
            leftFoot: CGPoint(x: 175, y: 290),
            rightHip: CGPoint(x: 215, y: 180),
            rightKnee: CGPoint(x: 220, y: 240),
            rightFoot: CGPoint(x: 225, y: 290),
            barPosition: CGPoint(x: 200, y: 45)
        )
    )

    // MARK: - Bent-over Row Silhouette

    static let bentOverRow = ExerciseSilhouette(
        name: "Bent-over Row",
        startPose: SilhouettePose(
            head: CGPoint(x: 200, y: 120),
            shoulders: CGPoint(x: 200, y: 170),
            hips: CGPoint(x: 200, y: 230),
            leftShoulder: CGPoint(x: 175, y: 170),
            leftElbow: CGPoint(x: 170, y: 220),
            leftHand: CGPoint(x: 175, y: 280),
            rightShoulder: CGPoint(x: 225, y: 170),
            rightElbow: CGPoint(x: 230, y: 220),
            rightHand: CGPoint(x: 225, y: 280),
            leftHip: CGPoint(x: 185, y: 230),
            leftKnee: CGPoint(x: 180, y: 290),
            leftFoot: CGPoint(x: 175, y: 350),
            rightHip: CGPoint(x: 215, y: 230),
            rightKnee: CGPoint(x: 220, y: 290),
            rightFoot: CGPoint(x: 225, y: 350),
            barPosition: CGPoint(x: 200, y: 290)
        ),
        endPose: SilhouettePose(
            head: CGPoint(x: 200, y: 120),
            shoulders: CGPoint(x: 200, y: 170),
            hips: CGPoint(x: 200, y: 230),
            leftShoulder: CGPoint(x: 175, y: 170),
            leftElbow: CGPoint(x: 160, y: 180),
            leftHand: CGPoint(x: 175, y: 190),
            rightShoulder: CGPoint(x: 225, y: 170),
            rightElbow: CGPoint(x: 240, y: 180),
            rightHand: CGPoint(x: 225, y: 190),
            leftHip: CGPoint(x: 185, y: 230),
            leftKnee: CGPoint(x: 180, y: 290),
            leftFoot: CGPoint(x: 175, y: 350),
            rightHip: CGPoint(x: 215, y: 230),
            rightKnee: CGPoint(x: 220, y: 290),
            rightFoot: CGPoint(x: 225, y: 350),
            barPosition: CGPoint(x: 200, y: 195)
        )
    )

    // MARK: - Lunge Silhouette

    static let lunge = ExerciseSilhouette(
        name: "Lunge",
        startPose: SilhouettePose(
            head: CGPoint(x: 200, y: 50),
            shoulders: CGPoint(x: 200, y: 100),
            hips: CGPoint(x: 200, y: 200),
            leftShoulder: CGPoint(x: 175, y: 100),
            leftElbow: CGPoint(x: 170, y: 150),
            leftHand: CGPoint(x: 165, y: 190),
            rightShoulder: CGPoint(x: 225, y: 100),
            rightElbow: CGPoint(x: 230, y: 150),
            rightHand: CGPoint(x: 235, y: 190),
            leftHip: CGPoint(x: 185, y: 200),
            leftKnee: CGPoint(x: 180, y: 280),
            leftFoot: CGPoint(x: 175, y: 350),
            rightHip: CGPoint(x: 215, y: 200),
            rightKnee: CGPoint(x: 220, y: 280),
            rightFoot: CGPoint(x: 225, y: 350)
        ),
        endPose: SilhouettePose(
            head: CGPoint(x: 200, y: 100),
            shoulders: CGPoint(x: 200, y: 150),
            hips: CGPoint(x: 200, y: 240),
            leftShoulder: CGPoint(x: 175, y: 150),
            leftElbow: CGPoint(x: 170, y: 200),
            leftHand: CGPoint(x: 165, y: 240),
            rightShoulder: CGPoint(x: 225, y: 150),
            rightElbow: CGPoint(x: 230, y: 200),
            rightHand: CGPoint(x: 235, y: 240),
            leftHip: CGPoint(x: 185, y: 240),
            leftKnee: CGPoint(x: 150, y: 310),
            leftFoot: CGPoint(x: 140, y: 350),
            rightHip: CGPoint(x: 215, y: 240),
            rightKnee: CGPoint(x: 250, y: 290),
            rightFoot: CGPoint(x: 270, y: 350)
        )
    )

    // MARK: - Lat Pulldown Silhouette

    static let latPulldown = ExerciseSilhouette(
        name: "Lat Pulldown",
        startPose: SilhouettePose(
            head: CGPoint(x: 200, y: 80),
            shoulders: CGPoint(x: 200, y: 130),
            hips: CGPoint(x: 200, y: 230),
            leftShoulder: CGPoint(x: 175, y: 130),
            leftElbow: CGPoint(x: 160, y: 100),
            leftHand: CGPoint(x: 140, y: 70),
            rightShoulder: CGPoint(x: 225, y: 130),
            rightElbow: CGPoint(x: 240, y: 100),
            rightHand: CGPoint(x: 260, y: 70),
            leftHip: CGPoint(x: 185, y: 230),
            leftKnee: CGPoint(x: 180, y: 280),
            leftFoot: CGPoint(x: 175, y: 320),
            rightHip: CGPoint(x: 215, y: 230),
            rightKnee: CGPoint(x: 220, y: 280),
            rightFoot: CGPoint(x: 225, y: 320),
            barPosition: CGPoint(x: 200, y: 65)
        ),
        endPose: SilhouettePose(
            head: CGPoint(x: 200, y: 80),
            shoulders: CGPoint(x: 200, y: 130),
            hips: CGPoint(x: 200, y: 230),
            leftShoulder: CGPoint(x: 175, y: 130),
            leftElbow: CGPoint(x: 165, y: 155),
            leftHand: CGPoint(x: 160, y: 140),
            rightShoulder: CGPoint(x: 225, y: 130),
            rightElbow: CGPoint(x: 235, y: 155),
            rightHand: CGPoint(x: 240, y: 140),
            leftHip: CGPoint(x: 185, y: 230),
            leftKnee: CGPoint(x: 180, y: 280),
            leftFoot: CGPoint(x: 175, y: 320),
            rightHip: CGPoint(x: 215, y: 230),
            rightKnee: CGPoint(x: 220, y: 280),
            rightFoot: CGPoint(x: 225, y: 320),
            barPosition: CGPoint(x: 200, y: 135)
        )
    )

    // MARK: - Generic Standing Pose

    static let standing = ExerciseSilhouette(
        name: "Standing",
        startPose: SilhouettePose(
            head: CGPoint(x: 200, y: 50),
            shoulders: CGPoint(x: 200, y: 100),
            hips: CGPoint(x: 200, y: 200),
            leftShoulder: CGPoint(x: 175, y: 100),
            leftElbow: CGPoint(x: 170, y: 160),
            leftHand: CGPoint(x: 165, y: 210),
            rightShoulder: CGPoint(x: 225, y: 100),
            rightElbow: CGPoint(x: 230, y: 160),
            rightHand: CGPoint(x: 235, y: 210),
            leftHip: CGPoint(x: 185, y: 200),
            leftKnee: CGPoint(x: 180, y: 280),
            leftFoot: CGPoint(x: 175, y: 350),
            rightHip: CGPoint(x: 215, y: 200),
            rightKnee: CGPoint(x: 220, y: 280),
            rightFoot: CGPoint(x: 225, y: 350)
        ),
        endPose: SilhouettePose(
            head: CGPoint(x: 200, y: 50),
            shoulders: CGPoint(x: 200, y: 100),
            hips: CGPoint(x: 200, y: 200),
            leftShoulder: CGPoint(x: 175, y: 100),
            leftElbow: CGPoint(x: 165, y: 140),
            leftHand: CGPoint(x: 160, y: 180),
            rightShoulder: CGPoint(x: 225, y: 100),
            rightElbow: CGPoint(x: 235, y: 140),
            rightHand: CGPoint(x: 240, y: 180),
            leftHip: CGPoint(x: 185, y: 200),
            leftKnee: CGPoint(x: 180, y: 280),
            leftFoot: CGPoint(x: 175, y: 350),
            rightHip: CGPoint(x: 215, y: 200),
            rightKnee: CGPoint(x: 220, y: 280),
            rightFoot: CGPoint(x: 225, y: 350)
        )
    )
}

// MARK: - CGPoint Extension

private extension CGPoint {
    func interpolated(to other: CGPoint, progress: Double) -> CGPoint {
        CGPoint(
            x: x + (other.x - x) * progress,
            y: y + (other.y - y) * progress
        )
    }
}

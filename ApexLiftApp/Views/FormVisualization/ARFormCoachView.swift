import SwiftUI
import ARKit
import RealityKit

/// AR camera view with real-time form coaching
struct ARFormCoachView: View {
    let exercise: WorkoutExercise

    @State private var formCoach = ARFormCoach()
    @State private var showGoldenPath = true
    @State private var showSummary = false

    var body: some View {
        ZStack {
            // AR Camera Feed
            ARViewContainer(formCoach: formCoach, exercise: exercise)
                .ignoresSafeArea()

            // Overlay UI
            VStack {
                // Header
                header

                Spacer()

                // Form Feedback Cards
                feedbackOverlay

                // Controls
                controls
            }
        }
        .onAppear {
            formCoach.clearHistory()
            formCoach.startSession(for: exercise)
        }
        .onDisappear {
            formCoach.stopSession()
        }
        .sheet(isPresented: $showSummary) {
            FormFeedbackSummaryView(
                summary: formCoach.getFeedbackSummary(),
                exerciseName: exercise.exercise?.name ?? "Exercise"
            )
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: ApexTheme.Spacing.sm) {
                Text("AR FORM COACH")
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.textSecondary)
                    .fontWeight(.bold)

                Text(exercise.exercise?.name ?? "Exercise")
                    .font(ApexTheme.Typography.title3)
                    .foregroundColor(ApexTheme.textPrimary)
                    .fontWeight(.bold)
            }

            Spacer()

            // Rep Counter
            VStack(spacing: 4) {
                Text("\(formCoach.currentRep)")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundColor(ApexTheme.electricAmber)

                Text("REPS")
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.textSecondary)
                    .fontWeight(.bold)
            }
        }
        .padding(ApexTheme.Spacing.md)
        .background(ApexTheme.darkGray.opacity(0.9))
        .cornerRadius(ApexTheme.CornerRadius.md)
        .padding(.horizontal, ApexTheme.Spacing.lg)
        .padding(.top, ApexTheme.Spacing.lg)
    }

    // MARK: - Feedback Overlay

    private var feedbackOverlay: some View {
        VStack(spacing: ApexTheme.Spacing.sm) {
            ForEach(Array(formCoach.formFeedback.enumerated()), id: \.offset) { index, feedback in
                HStack(spacing: ApexTheme.Spacing.md) {
                    Image(systemName: feedback.severity.icon)
                        .foregroundColor(feedback.severity.color)
                        .font(.title2)

                    Text(feedback.message)
                        .font(ApexTheme.Typography.callout)
                        .foregroundColor(ApexTheme.textPrimary)
                        .fontWeight(.semibold)

                    Spacer()
                }
                .padding(ApexTheme.Spacing.md)
                .background(ApexTheme.darkGray.opacity(0.95))
                .cornerRadius(ApexTheme.CornerRadius.md)
                .shadow(color: feedback.severity.color.opacity(0.3), radius: 10)
            }
        }
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }

    // MARK: - Controls

    private var controls: some View {
        HStack(spacing: ApexTheme.Spacing.lg) {
            // Toggle Golden Path
            Button(action: { showGoldenPath.toggle() }) {
                VStack(spacing: 4) {
                    Image(systemName: showGoldenPath ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                        .font(.title2)

                    Text("Golden Path")
                        .font(ApexTheme.Typography.caption)
                }
                .foregroundColor(showGoldenPath ? ApexTheme.electricAmber : ApexTheme.textSecondary)
            }

            Spacer()

            // Depth indicator (for squats/deadlifts)
            if let depth = formCoach.currentDepth {
                VStack(spacing: 4) {
                    Text("DEPTH")
                        .font(ApexTheme.Typography.caption)
                        .foregroundColor(ApexTheme.textSecondary)

                    Text(depthPercentage(depth))
                        .font(ApexTheme.Typography.title2)
                        .foregroundColor(depthColor(depth))
                        .fontWeight(.bold)
                }
            }

            Spacer()

            // View Summary button
            Button(action: { showSummary = true }) {
                VStack(spacing: 4) {
                    Image(systemName: "chart.bar.doc.horizontal.fill")
                        .font(.title2)

                    Text("Summary")
                        .font(ApexTheme.Typography.caption)
                }
                .foregroundColor(formCoach.currentRep > 0 ? ApexTheme.electricAmber : ApexTheme.textSecondary)
            }
            .disabled(formCoach.currentRep == 0)
        }
        .padding(ApexTheme.Spacing.lg)
        .background(ApexTheme.darkGray.opacity(0.9))
        .cornerRadius(ApexTheme.CornerRadius.lg)
        .padding(.horizontal, ApexTheme.Spacing.lg)
        .padding(.bottom, ApexTheme.Spacing.lg)
    }

    // MARK: - Helper Methods

    private func depthPercentage(_ depth: Double) -> String {
        let percentage = Int((1.0 - max(-0.5, min(0.5, depth))) * 100)
        return "\(percentage)%"
    }

    private func depthColor(_ depth: Double) -> Color {
        if depth < -0.1 { return .green }      // Below parallel
        else if depth < 0.2 { return .orange } // At parallel
        else { return .red }                    // Above parallel
    }
}

// MARK: - AR View Container

struct ARViewContainer: UIViewRepresentable {
    let formCoach: ARFormCoach
    let exercise: WorkoutExercise

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)

        // Configure AR session
        if let session = formCoach.arSession {
            arView.session = session
        }

        // Add session delegate
        context.coordinator.arView = arView
        arView.session.delegate = context.coordinator

        return arView
    }

    func updateUIView(_ arView: ARView, context: Context) {
        // Update handled by coordinator
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(formCoach: formCoach, exercise: exercise)
    }

    // MARK: - Coordinator

    class Coordinator: NSObject, ARSessionDelegate {
        let formCoach: ARFormCoach
        let exercise: WorkoutExercise
        weak var arView: ARView?

        // Skeleton overlay
        private var skeletonAnchor: AnchorEntity?
        private var jointNodes: [VNHumanBodyPoseObservation.JointName: ModelEntity] = [:]

        // Golden path
        private var goldenPathEntity: ModelEntity?

        init(formCoach: ARFormCoach, exercise: WorkoutExercise) {
            self.formCoach = formCoach
            self.exercise = exercise
            super.init()
        }

        // MARK: - AR Session Delegate

        func session(_ session: ARSession, didUpdate frame: ARFrame) {
            // Process frame for body pose detection
            formCoach.processFrame(frame)

            // Update skeleton overlay
            updateSkeletonOverlay()

            // Update golden path
            if formCoach.isCompoundLift {
                updateGoldenPath()
            }
        }

        // MARK: - Skeleton Overlay

        private func updateSkeletonOverlay() {
            guard let arView = arView else { return }

            // Create skeleton anchor if needed
            if skeletonAnchor == nil {
                let anchor = AnchorEntity(world: .zero)
                arView.scene.addAnchor(anchor)
                skeletonAnchor = anchor
            }

            guard let anchor = skeletonAnchor else { return }

            // Update joint positions
            for (jointName, point) in formCoach.skeletonPoints {
                // Create joint node if it doesn't exist
                if jointNodes[jointName] == nil {
                    let joint = createJointNode()
                    anchor.addChild(joint)
                    jointNodes[jointName] = joint
                }

                // Update position (convert from normalized screen space to 3D)
                if let joint = jointNodes[jointName] {
                    // This is a simplified conversion - in production would need proper depth mapping
                    let x = Float(point.x - 0.5) * 2.0
                    let y = Float(point.y - 0.5) * 2.0
                    joint.position = SIMD3(x: x, y: y, z: -2.0)
                }
            }

            // Draw skeleton connections
            drawSkeletonConnections(in: anchor)
        }

        private func createJointNode() -> ModelEntity {
            let sphere = MeshResource.generateSphere(radius: 0.02)
            let material = SimpleMaterial(color: UIColor(Color(hex: "#FFBF00")), isMetallic: false)
            return ModelEntity(mesh: sphere, materials: [material])
        }

        private func drawSkeletonConnections(in anchor: AnchorEntity) {
            // Define bone connections
            let connections: [(VNHumanBodyPoseObservation.JointName, VNHumanBodyPoseObservation.JointName)] = [
                (.neck, .rightShoulder),
                (.neck, .leftShoulder),
                (.rightShoulder, .rightElbow),
                (.rightElbow, .rightWrist),
                (.leftShoulder, .leftElbow),
                (.leftElbow, .leftWrist),
                (.neck, .root),
                (.root, .rightHip),
                (.root, .leftHip),
                (.rightHip, .rightKnee),
                (.rightKnee, .rightAnkle),
                (.leftHip, .leftKnee),
                (.leftKnee, .leftAnkle)
            ]

            // Draw lines between joints (simplified - would need proper line rendering in production)
            for (joint1, joint2) in connections {
                if let _ = jointNodes[joint1],
                   let _ = jointNodes[joint2] {
                    // Line rendering would be implemented here
                    // For now, joints are visible as spheres
                }
            }
        }

        // MARK: - Golden Path

        private func updateGoldenPath() {
            guard let _ = arView else { return }

            // Create golden path entity if needed
            if goldenPathEntity == nil {
                let cylinder = MeshResource.generateCylinder(height: 2.0, radius: 0.005)
                let material = SimpleMaterial(
                    color: UIColor(Color(hex: "#FFBF00")).withAlphaComponent(0.7),
                    isMetallic: false
                )
                let entity = ModelEntity(mesh: cylinder, materials: [material])
                entity.position = SIMD3(x: 0, y: 0, z: -2.0)

                if let anchor = skeletonAnchor {
                    anchor.addChild(entity)
                    goldenPathEntity = entity
                }
            }

            // The golden path is a vertical dotted line showing ideal bar path
            // Position would be updated based on user's foot position
        }
    }
}

// MARK: - Preview

#Preview {
    ARFormCoachView(
        exercise: WorkoutExercise(
            orderIndex: 1,
            exerciseLabel: "1",
            sets: 5,
            reps: 5,
            tempo: "2010",
            restSeconds: 120,
            groupNumber: nil,
            isCircuit: false
        )
    )
}

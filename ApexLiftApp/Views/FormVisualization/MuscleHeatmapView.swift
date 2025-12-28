import SwiftUI
import SceneKit

/// 3D mannequin view with muscle group highlighting
struct MuscleHeatmapView: View {
    let exercise: WorkoutExercise
    let isVShapeSeries: Bool

    @State private var muscleActivations: [MuscleMapper.MuscleActivation] = []
    @State private var rotationAngle: Double = 0

    var body: some View {
        VStack(spacing: ApexTheme.Spacing.md) {
            // Title
            Text("MUSCLE ACTIVATION")
                .font(ApexTheme.Typography.caption)
                .foregroundColor(ApexTheme.textSecondary)
                .fontWeight(.bold)

            // 3D Scene
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: ApexTheme.CornerRadius.lg)
                    .fill(ApexTheme.darkGray)

                // SceneKit view
                SceneKitMannequinView(
                    muscleActivations: muscleActivations,
                    rotationAngle: rotationAngle
                )
                .frame(height: 300)
                .cornerRadius(ApexTheme.CornerRadius.lg)

                // Rotation controls overlay
                VStack {
                    Spacer()

                    HStack(spacing: ApexTheme.Spacing.lg) {
                        Button(action: { withAnimation { rotationAngle -= 90 } }) {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.title2)
                                .foregroundColor(ApexTheme.electricAmber)
                                .padding(12)
                                .background(ApexTheme.mediumGray.opacity(0.9))
                                .cornerRadius(ApexTheme.CornerRadius.sm)
                        }

                        Button(action: { withAnimation { rotationAngle += 90 } }) {
                            Image(systemName: "arrow.clockwise")
                                .font(.title2)
                                .foregroundColor(ApexTheme.electricAmber)
                                .padding(12)
                                .background(ApexTheme.mediumGray.opacity(0.9))
                                .cornerRadius(ApexTheme.CornerRadius.sm)
                        }
                    }
                    .padding(.bottom, ApexTheme.Spacing.md)
                }
            }

            // Muscle list
            muscleActivationList
        }
        .padding(.horizontal, ApexTheme.Spacing.lg)
        .onAppear {
            muscleActivations = MuscleMapper.muscleActivations(
                for: exercise,
                isVShapeSeries: isVShapeSeries
            )
        }
    }

    // MARK: - Muscle Activation List

    private var muscleActivationList: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Spacing.sm) {
            ForEach(Array(muscleActivations.enumerated()), id: \.offset) { index, activation in
                HStack(spacing: ApexTheme.Spacing.md) {
                    // Intensity indicator
                    Circle()
                        .fill(activation.intensity.color)
                        .frame(width: 16, height: 16)
                        .shadow(color: activation.intensity.color, radius: activation.intensity.glowRadius / 3)

                    // Muscle name
                    Text(activation.muscle.rawValue)
                        .font(ApexTheme.Typography.callout)
                        .foregroundColor(ApexTheme.textPrimary)

                    Spacer()

                    // Intensity label
                    Text(intensityLabel(activation.intensity))
                        .font(ApexTheme.Typography.caption)
                        .foregroundColor(ApexTheme.textSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(ApexTheme.mediumGray)
                        .cornerRadius(ApexTheme.CornerRadius.sm)
                }
                .padding(.vertical, 4)
            }
        }
        .padding(ApexTheme.Spacing.md)
        .background(ApexTheme.mediumGray)
        .cornerRadius(ApexTheme.CornerRadius.md)
    }

    private func intensityLabel(_ intensity: MuscleMapper.ActivationIntensity) -> String {
        switch intensity {
        case .primary: return "PRIMARY"
        case .secondary: return "SECONDARY"
        case .tertiary: return "TERTIARY"
        case .vShapeAmplified: return "V-SHAPE FOCUS"
        }
    }
}

// MARK: - SceneKit Mannequin View

struct SceneKitMannequinView: UIViewRepresentable {
    let muscleActivations: [MuscleMapper.MuscleActivation]
    let rotationAngle: Double

    func makeUIView(context: Context) -> SCNView {
        let sceneView = SCNView()
        sceneView.backgroundColor = UIColor(ApexTheme.darkGray)
        sceneView.autoenablesDefaultLighting = true
        sceneView.allowsCameraControl = false

        // Create scene
        let scene = SCNScene()
        sceneView.scene = scene

        // Create mannequin
        let mannequin = createMannequin()
        scene.rootNode.addChildNode(mannequin)

        // Camera
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(x: 0, y: 0, z: 5)
        scene.rootNode.addChildNode(cameraNode)

        // Ambient light
        let ambientLight = SCNNode()
        ambientLight.light = SCNLight()
        ambientLight.light!.type = .ambient
        ambientLight.light!.color = UIColor(white: 0.3, alpha: 1.0)
        scene.rootNode.addChildNode(ambientLight)

        return sceneView
    }

    func updateUIView(_ sceneView: SCNView, context: Context) {
        guard let mannequin = sceneView.scene?.rootNode.childNode(withName: "mannequin", recursively: false) else {
            return
        }

        // Update rotation
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.3
        mannequin.eulerAngles.y = Float(rotationAngle * .pi / 180)
        SCNTransaction.commit()

        // Update muscle highlighting
        highlightMuscles(in: mannequin)
    }

    // MARK: - Mannequin Creation

    private func createMannequin() -> SCNNode {
        let mannequin = SCNNode()
        mannequin.name = "mannequin"

        // Head
        let head = createBodyPart(
            geometry: SCNSphere(radius: 0.15),
            position: SCNVector3(0, 1.4, 0),
            name: "head",
            color: .gray
        )
        mannequin.addChildNode(head)

        // Torso
        let torso = createBodyPart(
            geometry: SCNBox(width: 0.5, height: 0.8, length: 0.3, chamferRadius: 0.05),
            position: SCNVector3(0, 0.7, 0),
            name: "torso",
            color: .gray
        )
        mannequin.addChildNode(torso)

        // Chest (upper torso)
        let chest = createBodyPart(
            geometry: SCNBox(width: 0.5, height: 0.3, length: 0.25, chamferRadius: 0.05),
            position: SCNVector3(0, 1.0, 0.02),
            name: MuscleMapper.MuscleGroup.chest.rawValue,
            color: .darkGray
        )
        mannequin.addChildNode(chest)

        // Lats (back width)
        let lats = createBodyPart(
            geometry: SCNBox(width: 0.6, height: 0.5, length: 0.15, chamferRadius: 0.05),
            position: SCNVector3(0, 0.8, -0.1),
            name: MuscleMapper.MuscleGroup.lats.rawValue,
            color: .darkGray
        )
        mannequin.addChildNode(lats)

        // Shoulders (deltoids)
        let leftShoulder = createBodyPart(
            geometry: SCNSphere(radius: 0.12),
            position: SCNVector3(-0.35, 1.1, 0),
            name: MuscleMapper.MuscleGroup.sideDelts.rawValue + "_left",
            color: .darkGray
        )
        let rightShoulder = createBodyPart(
            geometry: SCNSphere(radius: 0.12),
            position: SCNVector3(0.35, 1.1, 0),
            name: MuscleMapper.MuscleGroup.sideDelts.rawValue + "_right",
            color: .darkGray
        )
        mannequin.addChildNode(leftShoulder)
        mannequin.addChildNode(rightShoulder)

        // Arms
        let leftArm = createBodyPart(
            geometry: SCNCylinder(radius: 0.06, height: 0.6),
            position: SCNVector3(-0.35, 0.7, 0),
            name: MuscleMapper.MuscleGroup.biceps.rawValue + "_left",
            color: .gray
        )
        let rightArm = createBodyPart(
            geometry: SCNCylinder(radius: 0.06, height: 0.6),
            position: SCNVector3(0.35, 0.7, 0),
            name: MuscleMapper.MuscleGroup.biceps.rawValue + "_right",
            color: .gray
        )
        mannequin.addChildNode(leftArm)
        mannequin.addChildNode(rightArm)

        // Hips
        let hips = createBodyPart(
            geometry: SCNBox(width: 0.4, height: 0.2, length: 0.3, chamferRadius: 0.05),
            position: SCNVector3(0, 0.2, 0),
            name: "hips",
            color: .gray
        )
        mannequin.addChildNode(hips)

        // Quads
        let leftQuad = createBodyPart(
            geometry: SCNCylinder(radius: 0.1, height: 0.5),
            position: SCNVector3(-0.12, -0.25, 0),
            name: MuscleMapper.MuscleGroup.quads.rawValue + "_left",
            color: .darkGray
        )
        let rightQuad = createBodyPart(
            geometry: SCNCylinder(radius: 0.1, height: 0.5),
            position: SCNVector3(0.12, -0.25, 0),
            name: MuscleMapper.MuscleGroup.quads.rawValue + "_right",
            color: .darkGray
        )
        mannequin.addChildNode(leftQuad)
        mannequin.addChildNode(rightQuad)

        // Hamstrings (back of legs)
        let leftHamstring = createBodyPart(
            geometry: SCNCylinder(radius: 0.09, height: 0.5),
            position: SCNVector3(-0.12, -0.25, -0.05),
            name: MuscleMapper.MuscleGroup.hamstrings.rawValue + "_left",
            color: .darkGray
        )
        let rightHamstring = createBodyPart(
            geometry: SCNCylinder(radius: 0.09, height: 0.5),
            position: SCNVector3(0.12, -0.25, -0.05),
            name: MuscleMapper.MuscleGroup.hamstrings.rawValue + "_right",
            color: .darkGray
        )
        mannequin.addChildNode(leftHamstring)
        mannequin.addChildNode(rightHamstring)

        // Lower legs
        let leftLeg = createBodyPart(
            geometry: SCNCylinder(radius: 0.06, height: 0.5),
            position: SCNVector3(-0.12, -0.75, 0),
            name: "leg_left",
            color: .gray
        )
        let rightLeg = createBodyPart(
            geometry: SCNCylinder(radius: 0.06, height: 0.5),
            position: SCNVector3(0.12, -0.75, 0),
            name: "leg_right",
            color: .gray
        )
        mannequin.addChildNode(leftLeg)
        mannequin.addChildNode(rightLeg)

        return mannequin
    }

    private func createBodyPart(
        geometry: SCNGeometry,
        position: SCNVector3,
        name: String,
        color: UIColor
    ) -> SCNNode {
        let node = SCNNode(geometry: geometry)
        node.position = position
        node.name = name

        let material = SCNMaterial()
        material.diffuse.contents = color
        material.emission.contents = UIColor.black
        geometry.materials = [material]

        return node
    }

    // MARK: - Muscle Highlighting

    private func highlightMuscles(in mannequin: SCNNode) {
        // Reset all muscle highlights
        mannequin.childNodes.forEach { node in
            if let geometry = node.geometry,
               let material = geometry.materials.first {
                material.emission.contents = UIColor.black
                material.diffuse.contents = UIColor.gray
            }
        }

        // Highlight activated muscles
        for activation in muscleActivations {
            let muscleName = activation.muscle.rawValue
            let amberColor = UIColor(Color(hex: "#FFBF00"))

            // Find and highlight muscle nodes
            let muscleNodes = mannequin.childNodes.filter { node in
                node.name == muscleName ||
                node.name == muscleName + "_left" ||
                node.name == muscleName + "_right"
            }

            for node in muscleNodes {
                if let geometry = node.geometry,
                   let material = geometry.materials.first {
                    // Set emission (glow)
                    material.emission.contents = amberColor.withAlphaComponent(CGFloat(activation.intensity.rawValue))

                    // Set diffuse color
                    material.diffuse.contents = amberColor.withAlphaComponent(0.7)

                    // Add bloom effect for V-Shape amplified
                    if activation.intensity == .vShapeAmplified {
                        material.emission.intensity = 2.0
                    } else {
                        material.emission.intensity = 1.0
                    }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    MuscleHeatmapView(
        exercise: WorkoutExercise(
            orderIndex: 1,
            exerciseLabel: "1",
            sets: 5,
            reps: 5,
            tempo: "2010",
            restSeconds: 120,
            groupNumber: nil,
            isCircuit: false
        ),
        isVShapeSeries: false
    )
    .background(ApexTheme.trueBlack)
}

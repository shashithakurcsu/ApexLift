import SwiftUI

/// Displays tempo-synchronized vector silhouette animations
struct DynamicFormView: View {
    let exercise: WorkoutExercise
    @State private var animationEngine: TempoAnimationEngine
    @State private var silhouette: ExerciseSilhouette

    init(exercise: WorkoutExercise) {
        self.exercise = exercise
        _animationEngine = State(initialValue: TempoAnimationEngine(tempo: exercise.tempo, targetReps: 0))
        _silhouette = State(initialValue: ExerciseSilhouette.forExercise(named: exercise.exercise?.name ?? "Standing"))
    }

    var body: some View {
        VStack(spacing: ApexTheme.Spacing.xl) {
            // Silhouette Animation Canvas
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: ApexTheme.CornerRadius.lg)
                    .fill(ApexTheme.darkGray)

                // Animated Silhouette
                SilhouetteCanvas(
                    silhouette: silhouette,
                    progress: animationEngine.movementProgress
                )
                .padding(ApexTheme.Spacing.lg)
            }
            .frame(height: 400)
            .padding(.horizontal, ApexTheme.Spacing.lg)

            // Tempo Info & Controls
            tempoControls

            // Phase Indicator
            phaseIndicator
        }
        .onAppear {
            animationEngine.start()
        }
        .onDisappear {
            animationEngine.stop()
        }
    }

    // MARK: - Tempo Controls

    private var tempoControls: some View {
        VStack(spacing: ApexTheme.Spacing.md) {
            // Tempo Display
            HStack(spacing: 8) {
                ForEach(Array(exercise.tempo.enumerated()), id: \.offset) { index, char in
                    Text(String(char))
                        .font(ApexTheme.Typography.title1)
                        .foregroundColor(colorForPhase(index))
                        .fontWeight(.black)
                        .frame(width: 50, height: 60)
                        .background(ApexTheme.mediumGray)
                        .cornerRadius(ApexTheme.CornerRadius.sm)
                        .overlay(
                            RoundedRectangle(cornerRadius: ApexTheme.CornerRadius.sm)
                                .stroke(isPhaseActive(index) ? ApexTheme.electricAmber : .clear, lineWidth: 3)
                        )
                }
            }

            // Tempo Legend
            HStack(spacing: 16) {
                FormTempoLegendItem(label: "ECC", color: colorForPhase(0))
                FormTempoLegendItem(label: "BTM", color: colorForPhase(1))
                FormTempoLegendItem(label: "CON", color: colorForPhase(2))
                FormTempoLegendItem(label: "TOP", color: colorForPhase(3))
            }

            // Play/Pause Button
            Button(action: toggleAnimation) {
                HStack {
                    Image(systemName: animationEngine.isAnimating ? "pause.fill" : "play.fill")
                    Text(animationEngine.isAnimating ? "Pause" : "Start")
                }
                .font(ApexTheme.Typography.headline)
                .foregroundColor(ApexTheme.trueBlack)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity)
                .padding(ApexTheme.Spacing.md)
                .background(ApexTheme.electricAmber)
                .cornerRadius(ApexTheme.CornerRadius.md)
            }
        }
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }

    // MARK: - Phase Indicator

    private var phaseIndicator: some View {
        VStack(spacing: ApexTheme.Spacing.sm) {
            Text(animationEngine.currentPhase.name.uppercased())
                .font(ApexTheme.Typography.caption)
                .foregroundColor(ApexTheme.textSecondary)
                .fontWeight(.bold)

            // Progress Bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: 4)
                        .fill(ApexTheme.mediumGray)

                    // Progress Fill
                    RoundedRectangle(cornerRadius: 4)
                        .fill(ApexTheme.electricAmber)
                        .frame(width: geometry.size.width * animationEngine.movementProgress)
                }
            }
            .frame(height: 8)

            Text("Rep \(animationEngine.repCount + 1)")
                .font(ApexTheme.Typography.subheadline)
                .foregroundColor(ApexTheme.textPrimary)
        }
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }

    // MARK: - Helper Methods

    private func colorForPhase(_ index: Int) -> Color {
        switch index {
        case 0: return ApexTheme.electricAmber  // Eccentric
        case 1: return .orange                  // Bottom pause
        case 2: return .green                   // Concentric
        case 3: return .blue                    // Top pause
        default: return ApexTheme.textSecondary
        }
    }

    private func isPhaseActive(_ index: Int) -> Bool {
        switch (index, animationEngine.currentPhase) {
        case (0, .eccentric): return true
        case (1, .bottomPause): return true
        case (2, .concentric): return true
        case (3, .topPause): return true
        default: return false
        }
    }

    private func toggleAnimation() {
        if animationEngine.isAnimating {
            animationEngine.stop()
        } else {
            animationEngine.start()
        }
    }
}

// MARK: - Silhouette Canvas

struct SilhouetteCanvas: View {
    let silhouette: ExerciseSilhouette
    let progress: Double

    var body: some View {
        Canvas { context, size in
            // Calculate current pose based on progress
            let currentPose = silhouette.startPose.interpolated(
                to: silhouette.endPose,
                progress: progress
            )

            // Scale to fit canvas
            let scale = min(size.width / 400, size.height / 400)
            let offsetX = (size.width - 400 * scale) / 2
            let offsetY = (size.height - 400 * scale) / 2

            func scaledPoint(_ point: CGPoint) -> CGPoint {
                CGPoint(
                    x: point.x * scale + offsetX,
                    y: point.y * scale + offsetY
                )
            }

            // Drawing style
            let strokeStyle = StrokeStyle(lineWidth: 4 * scale, lineCap: .round, lineJoin: .round)
            let amberColor = Color(hex: "#FFBF00")

            // Draw head (circle)
            let headCenter = scaledPoint(currentPose.head)
            let headRadius = 15.0 * scale
            context.stroke(
                Circle().path(in: CGRect(
                    x: headCenter.x - headRadius,
                    y: headCenter.y - headRadius,
                    width: headRadius * 2,
                    height: headRadius * 2
                )),
                with: .color(amberColor),
                lineWidth: 3 * scale
            )

            // Draw body lines
            drawLine(context, from: currentPose.head, to: currentPose.shoulders, scale: scale, offsetX: offsetX, offsetY: offsetY, color: amberColor, strokeStyle: strokeStyle)
            drawLine(context, from: currentPose.shoulders, to: currentPose.hips, scale: scale, offsetX: offsetX, offsetY: offsetY, color: amberColor, strokeStyle: strokeStyle)

            // Draw left arm
            drawLine(context, from: currentPose.leftShoulder, to: currentPose.leftElbow, scale: scale, offsetX: offsetX, offsetY: offsetY, color: amberColor, strokeStyle: strokeStyle)
            drawLine(context, from: currentPose.leftElbow, to: currentPose.leftHand, scale: scale, offsetX: offsetX, offsetY: offsetY, color: amberColor, strokeStyle: strokeStyle)

            // Draw right arm
            drawLine(context, from: currentPose.rightShoulder, to: currentPose.rightElbow, scale: scale, offsetX: offsetX, offsetY: offsetY, color: amberColor, strokeStyle: strokeStyle)
            drawLine(context, from: currentPose.rightElbow, to: currentPose.rightHand, scale: scale, offsetX: offsetX, offsetY: offsetY, color: amberColor, strokeStyle: strokeStyle)

            // Draw left leg
            drawLine(context, from: currentPose.leftHip, to: currentPose.leftKnee, scale: scale, offsetX: offsetX, offsetY: offsetY, color: amberColor, strokeStyle: strokeStyle)
            drawLine(context, from: currentPose.leftKnee, to: currentPose.leftFoot, scale: scale, offsetX: offsetX, offsetY: offsetY, color: amberColor, strokeStyle: strokeStyle)

            // Draw right leg
            drawLine(context, from: currentPose.rightHip, to: currentPose.rightKnee, scale: scale, offsetX: offsetX, offsetY: offsetY, color: amberColor, strokeStyle: strokeStyle)
            drawLine(context, from: currentPose.rightKnee, to: currentPose.rightFoot, scale: scale, offsetX: offsetX, offsetY: offsetY, color: amberColor, strokeStyle: strokeStyle)

            // Draw bar if present
            if let barPos = currentPose.barPosition {
                let barCenter = scaledPoint(barPos)
                let barWidth = 150.0 * scale
                let barPath = Path { path in
                    path.move(to: CGPoint(x: barCenter.x - barWidth / 2, y: barCenter.y))
                    path.addLine(to: CGPoint(x: barCenter.x + barWidth / 2, y: barCenter.y))
                }
                context.stroke(
                    barPath,
                    with: .color(amberColor.opacity(0.7)),
                    style: StrokeStyle(lineWidth: 6 * scale, lineCap: .round)
                )
            }
        }
    }

    private func drawLine(
        _ context: GraphicsContext,
        from: CGPoint,
        to: CGPoint,
        scale: Double,
        offsetX: Double,
        offsetY: Double,
        color: Color,
        strokeStyle: StrokeStyle
    ) {
        let path = Path { path in
            path.move(to: CGPoint(
                x: from.x * scale + offsetX,
                y: from.y * scale + offsetY
            ))
            path.addLine(to: CGPoint(
                x: to.x * scale + offsetX,
                y: to.y * scale + offsetY
            ))
        }
        context.stroke(path, with: .color(color), style: strokeStyle)
    }
}

// MARK: - Form Tempo Legend Item

struct FormTempoLegendItem: View {
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)

            Text(label)
                .font(ApexTheme.Typography.caption)
                .foregroundColor(ApexTheme.textSecondary)
        }
    }
}

// MARK: - Preview

#Preview {
    DynamicFormView(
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
    .background(ApexTheme.trueBlack)
}

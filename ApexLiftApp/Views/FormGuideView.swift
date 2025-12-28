import SwiftUI

struct FormGuideView: View {
    let exercise: Exercise?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                ApexTheme.trueBlack.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: ApexTheme.Spacing.xl) {
                        // Exercise Name
                        Text(exercise?.name ?? "Unknown Exercise")
                            .font(ApexTheme.Typography.title1)
                            .foregroundColor(ApexTheme.textPrimary)
                            .fontWeight(.bold)
                            .padding(.top, ApexTheme.Spacing.lg)

                        // Placeholder for exercise image/silhouette
                        // In production, you'd display actual workout images here
                        ZStack {
                            RoundedRectangle(cornerRadius: ApexTheme.CornerRadius.lg)
                                .fill(ApexTheme.darkGray)
                                .frame(height: 300)

                            VStack(spacing: ApexTheme.Spacing.md) {
                                Image(systemName: "figure.strengthtraining.traditional")
                                    .font(.system(size: 100))
                                    .foregroundColor(ApexTheme.electricAmber.opacity(0.3))

                                Text("Exercise Demonstration")
                                    .font(ApexTheme.Typography.subheadline)
                                    .foregroundColor(ApexTheme.textSecondary)
                            }
                        }
                        .padding(.horizontal, ApexTheme.Spacing.lg)

                        // Form Cues
                        if let formCues = exercise?.formCues, !formCues.isEmpty {
                            VStack(alignment: .leading, spacing: ApexTheme.Spacing.md) {
                                Text("FORM CUES")
                                    .font(ApexTheme.Typography.caption)
                                    .foregroundColor(ApexTheme.electricAmber)
                                    .fontWeight(.bold)

                                ForEach(Array(formCues.enumerated()), id: \.offset) { index, cue in
                                    FormCueRow(number: index + 1, cue: cue)
                                }
                            }
                            .padding(ApexTheme.Spacing.lg)
                            .background(ApexTheme.darkGray)
                            .cornerRadius(ApexTheme.CornerRadius.lg)
                            .padding(.horizontal, ApexTheme.Spacing.lg)
                        }

                        // Body Focus
                        if let bodyFocus = exercise?.bodyMapFocus, !bodyFocus.isEmpty {
                            VStack(alignment: .leading, spacing: ApexTheme.Spacing.md) {
                                Text("MUSCLES TARGETED")
                                    .font(ApexTheme.Typography.caption)
                                    .foregroundColor(ApexTheme.electricAmber)
                                    .fontWeight(.bold)

                                FlowLayout(spacing: ApexTheme.Spacing.sm) {
                                    ForEach(bodyFocus, id: \.self) { muscle in
                                        Text(muscle)
                                            .font(ApexTheme.Typography.caption)
                                            .foregroundColor(ApexTheme.textPrimary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(ApexTheme.mediumGray)
                                            .cornerRadius(ApexTheme.CornerRadius.sm)
                                    }
                                }
                            }
                            .padding(ApexTheme.Spacing.lg)
                            .background(ApexTheme.darkGray)
                            .cornerRadius(ApexTheme.CornerRadius.lg)
                            .padding(.horizontal, ApexTheme.Spacing.lg)
                        }

                        // Default Tempo
                        VStack(alignment: .leading, spacing: ApexTheme.Spacing.sm) {
                            Text("RECOMMENDED TEMPO")
                                .font(ApexTheme.Typography.caption)
                                .foregroundColor(ApexTheme.electricAmber)
                                .fontWeight(.bold)

                            HStack(spacing: 16) {
                                ForEach(Array((exercise?.defaultTempo ?? "2010").enumerated()), id: \.offset) { index, char in
                                    VStack(spacing: 4) {
                                        Text(String(char))
                                            .font(ApexTheme.Typography.title1)
                                            .foregroundColor(ApexTheme.electricAmber)
                                            .fontWeight(.bold)

                                        Text(tempoLabel(for: index))
                                            .font(ApexTheme.Typography.caption)
                                            .foregroundColor(ApexTheme.textSecondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .padding(ApexTheme.Spacing.lg)
                        .background(ApexTheme.darkGray)
                        .cornerRadius(ApexTheme.CornerRadius.lg)
                        .padding(.horizontal, ApexTheme.Spacing.lg)
                        .padding(.bottom, ApexTheme.Spacing.xl)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(ApexTheme.electricAmber)
                }
            }
            .toolbarBackground(ApexTheme.darkGray, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }

    private func tempoLabel(for index: Int) -> String {
        switch index {
        case 0: return "Eccentric"
        case 1: return "Bottom"
        case 2: return "Concentric"
        case 3: return "Top"
        default: return ""
        }
    }
}

struct FormCueRow: View {
    let number: Int
    let cue: String

    var body: some View {
        HStack(alignment: .top, spacing: ApexTheme.Spacing.md) {
            Text("\(number)")
                .font(ApexTheme.Typography.headline)
                .foregroundColor(ApexTheme.electricAmber)
                .fontWeight(.bold)
                .frame(width: 32, height: 32)
                .background(ApexTheme.mediumGray)
                .cornerRadius(16)

            Text(cue)
                .font(ApexTheme.Typography.callout)
                .foregroundColor(ApexTheme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()
        }
    }
}

// Simple flow layout for muscle tags
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.replacingUnspecifiedDimensions().width, subviews: subviews, spacing: spacing)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }

    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)

                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }

                positions.append(CGPoint(x: currentX, y: currentY))
                currentX += size.width + spacing
                lineHeight = max(lineHeight, size.height)
            }

            self.size = CGSize(width: maxWidth, height: currentY + lineHeight)
        }
    }
}

#Preview {
    FormGuideView(exercise: Exercise(
        name: "Squat",
        category: "Legs",
        bodyMapFocus: ["Quads", "Glutes", "Core"],
        formCues: [
            "Rest bar on back of shoulders",
            "Squat until thighs are parallel to floor",
            "Drive back up through heels"
        ],
        defaultTempo: "2010"
    ))
}

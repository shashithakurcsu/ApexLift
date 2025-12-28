import SwiftUI

/// Enhanced form guide with all visual coaching features
struct EnhancedFormGuideView: View {
    let exercise: WorkoutExercise
    let isVShapeSeries: Bool

    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab: FormTab = .silhouette

    enum FormTab: String, CaseIterable {
        case silhouette = "Silhouette"
        case muscles = "Muscles"
        case ar = "AR Coach"

        var icon: String {
            switch self {
            case .silhouette: return "figure.walk"
            case .muscles: return "figure.arms.open"
            case .ar: return "camera.viewfinder"
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ApexTheme.trueBlack.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Tab Picker
                    tabPicker

                    // Content
                    Group {
                        switch selectedTab {
                        case .silhouette:
                            DynamicFormView(exercise: exercise)

                        case .muscles:
                            ScrollView {
                                VStack(spacing: ApexTheme.Spacing.xl) {
                                    MuscleHeatmapView(
                                        exercise: exercise,
                                        isVShapeSeries: isVShapeSeries
                                    )

                                    // Form cues
                                    formCuesSection
                                }
                                .padding(.vertical, ApexTheme.Spacing.lg)
                            }

                        case .ar:
                            ARFormCoachView(exercise: exercise)
                        }
                    }
                    .animation(.easeInOut, value: selectedTab)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 2) {
                        Text("FORM GUIDE")
                            .font(ApexTheme.Typography.caption)
                            .foregroundColor(ApexTheme.textSecondary)

                        Text(exercise.exercise?.name ?? "Exercise")
                            .font(ApexTheme.Typography.headline)
                            .foregroundColor(ApexTheme.textPrimary)
                    }
                }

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
        .preferredColorScheme(.dark)
    }

    // MARK: - Tab Picker

    private var tabPicker: some View {
        HStack(spacing: 0) {
            ForEach(FormTab.allCases, id: \.self) { tab in
                Button(action: { withAnimation { selectedTab = tab } }) {
                    VStack(spacing: 8) {
                        Image(systemName: tab.icon)
                            .font(.title3)

                        Text(tab.rawValue)
                            .font(ApexTheme.Typography.caption)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(selectedTab == tab ? ApexTheme.electricAmber : ApexTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, ApexTheme.Spacing.md)
                    .background(
                        selectedTab == tab ?
                        ApexTheme.electricAmber.opacity(0.2) :
                        Color.clear
                    )
                }
            }
        }
        .background(ApexTheme.mediumGray)
    }

    // MARK: - Form Cues Section

    private var formCuesSection: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Spacing.md) {
            Text("FORM CUES")
                .font(ApexTheme.Typography.caption)
                .foregroundColor(ApexTheme.textSecondary)
                .fontWeight(.bold)
                .padding(.horizontal, ApexTheme.Spacing.lg)

            VStack(spacing: ApexTheme.Spacing.sm) {
                ForEach(Array((exercise.exercise?.formCues ?? []).enumerated()), id: \.offset) { index, cue in
                    HStack(alignment: .top, spacing: ApexTheme.Spacing.md) {
                        // Number badge
                        Text("\(index + 1)")
                            .font(ApexTheme.Typography.caption)
                            .foregroundColor(ApexTheme.trueBlack)
                            .fontWeight(.bold)
                            .frame(width: 24, height: 24)
                            .background(ApexTheme.electricAmber)
                            .cornerRadius(12)

                        // Cue text
                        Text(cue)
                            .font(ApexTheme.Typography.callout)
                            .foregroundColor(ApexTheme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)

                        Spacer()
                    }
                    .padding(ApexTheme.Spacing.md)
                    .background(ApexTheme.darkGray)
                    .cornerRadius(ApexTheme.CornerRadius.md)
                }
            }
            .padding(.horizontal, ApexTheme.Spacing.lg)
        }
    }
}

// MARK: - Preview

#Preview {
    EnhancedFormGuideView(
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
}

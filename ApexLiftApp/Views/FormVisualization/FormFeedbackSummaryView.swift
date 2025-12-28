import SwiftUI

/// Post-set summary view showing all form feedback collected during AR session
struct FormFeedbackSummaryView: View {
    let summary: FeedbackSummary
    let exerciseName: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                ApexTheme.trueBlack.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: ApexTheme.Spacing.xl) {
                        // Header Stats
                        headerStats

                        // Feedback by Severity
                        if summary.hasIssues {
                            severitySummary
                        }

                        // Feedback by Rep
                        if !summary.allFeedback.isEmpty {
                            feedbackByRep
                        } else {
                            noFeedbackView
                        }
                    }
                    .padding(.vertical, ApexTheme.Spacing.xl)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 2) {
                        Text("FORM ANALYSIS")
                            .font(ApexTheme.Typography.caption)
                            .foregroundColor(ApexTheme.textSecondary)

                        Text(exerciseName)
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

    // MARK: - Header Stats

    private var headerStats: some View {
        VStack(spacing: ApexTheme.Spacing.lg) {
            // Reps Analyzed
            VStack(spacing: 8) {
                Text("\(summary.totalReps)")
                    .font(.system(size: 64, weight: .black, design: .rounded))
                    .foregroundColor(ApexTheme.electricAmber)

                Text("REPS ANALYZED")
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.textSecondary)
                    .fontWeight(.bold)
            }

            // Issue Counts
            HStack(spacing: ApexTheme.Spacing.lg) {
                if summary.criticalCount > 0 {
                    StatBadge(
                        count: summary.criticalCount,
                        label: "Critical",
                        color: .red
                    )
                }

                if summary.warningCount > 0 {
                    StatBadge(
                        count: summary.warningCount,
                        label: "Warnings",
                        color: .orange
                    )
                }

                if summary.successCount > 0 {
                    StatBadge(
                        count: summary.successCount,
                        label: "Good",
                        color: .green
                    )
                }
            }
        }
        .padding(ApexTheme.Spacing.xl)
        .background(ApexTheme.darkGray)
        .cornerRadius(ApexTheme.CornerRadius.lg)
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }

    // MARK: - Severity Summary

    private var severitySummary: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Spacing.md) {
            Text("ISSUES DETECTED")
                .font(ApexTheme.Typography.caption)
                .foregroundColor(ApexTheme.textSecondary)
                .fontWeight(.bold)
                .padding(.horizontal, ApexTheme.Spacing.lg)

            VStack(spacing: ApexTheme.Spacing.sm) {
                // Critical issues
                if summary.criticalCount > 0 {
                    IssueSummaryRow(
                        severity: .critical,
                        count: summary.criticalCount,
                        message: "Critical form breaks detected"
                    )
                }

                // Warnings
                if summary.warningCount > 0 {
                    IssueSummaryRow(
                        severity: .warning,
                        count: summary.warningCount,
                        message: "Form improvements needed"
                    )
                }
            }
            .padding(.horizontal, ApexTheme.Spacing.lg)
        }
    }

    // MARK: - Feedback by Rep

    private var feedbackByRep: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Spacing.md) {
            Text("FEEDBACK BY REP")
                .font(ApexTheme.Typography.caption)
                .foregroundColor(ApexTheme.textSecondary)
                .fontWeight(.bold)
                .padding(.horizontal, ApexTheme.Spacing.lg)

            VStack(spacing: ApexTheme.Spacing.md) {
                ForEach(Array(summary.feedbackByRep.keys.sorted()), id: \.self) { repNumber in
                    if let feedbacks = summary.feedbackByRep[repNumber], !feedbacks.isEmpty {
                        RepFeedbackCard(repNumber: repNumber, feedbacks: feedbacks)
                    }
                }
            }
            .padding(.horizontal, ApexTheme.Spacing.lg)
        }
    }

    // MARK: - No Feedback View

    private var noFeedbackView: some View {
        VStack(spacing: ApexTheme.Spacing.md) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(.green)

            Text("Perfect Form!")
                .font(ApexTheme.Typography.title2)
                .foregroundColor(ApexTheme.textPrimary)
                .fontWeight(.bold)

            Text("No issues detected during your set")
                .font(ApexTheme.Typography.callout)
                .foregroundColor(ApexTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(ApexTheme.Spacing.xl)
        .background(ApexTheme.darkGray)
        .cornerRadius(ApexTheme.CornerRadius.lg)
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }
}

// MARK: - Supporting Views

struct StatBadge: View {
    let count: Int
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text("\(count)")
                .font(ApexTheme.Typography.title1)
                .foregroundColor(color)
                .fontWeight(.bold)

            Text(label)
                .font(ApexTheme.Typography.caption)
                .foregroundColor(ApexTheme.textSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(color.opacity(0.2))
        .cornerRadius(ApexTheme.CornerRadius.md)
    }
}

struct IssueSummaryRow: View {
    let severity: FormFeedback.Severity
    let count: Int
    let message: String

    var body: some View {
        HStack(spacing: ApexTheme.Spacing.md) {
            Image(systemName: severity.icon)
                .font(.title2)
                .foregroundColor(severity.color)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 4) {
                Text("\(count) × \(severity == .critical ? "Critical" : "Warning")")
                    .font(ApexTheme.Typography.callout)
                    .foregroundColor(ApexTheme.textPrimary)
                    .fontWeight(.semibold)

                Text(message)
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.textSecondary)
            }

            Spacer()
        }
        .padding(ApexTheme.Spacing.md)
        .background(severity.color.opacity(0.1))
        .cornerRadius(ApexTheme.CornerRadius.md)
    }
}

struct RepFeedbackCard: View {
    let repNumber: Int
    let feedbacks: [TimestampedFeedback]

    var body: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Spacing.sm) {
            // Rep Header
            HStack {
                Text("REP \(repNumber)")
                    .font(ApexTheme.Typography.headline)
                    .foregroundColor(ApexTheme.electricAmber)
                    .fontWeight(.bold)

                Spacer()

                // Issue count badge
                if feedbacks.contains(where: { $0.feedback.severity == .critical || $0.feedback.severity == .warning }) {
                    let issueCount = feedbacks.filter { $0.feedback.severity == .critical || $0.feedback.severity == .warning }.count
                    Text("\(issueCount) issue\(issueCount == 1 ? "" : "s")")
                        .font(ApexTheme.Typography.caption)
                        .foregroundColor(ApexTheme.textSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(ApexTheme.mediumGray)
                        .cornerRadius(ApexTheme.CornerRadius.sm)
                }
            }

            // Feedback items
            VStack(spacing: ApexTheme.Spacing.sm) {
                ForEach(feedbacks.sorted(by: { $0.feedback.severity.sortOrder < $1.feedback.severity.sortOrder })) { timestamped in
                    FeedbackRow(feedback: timestamped.feedback)
                }
            }
        }
        .padding(ApexTheme.Spacing.md)
        .background(ApexTheme.darkGray)
        .cornerRadius(ApexTheme.CornerRadius.md)
    }
}

struct FeedbackRow: View {
    let feedback: FormFeedback

    var body: some View {
        HStack(spacing: ApexTheme.Spacing.md) {
            Image(systemName: feedback.severity.icon)
                .foregroundColor(feedback.severity.color)
                .font(.callout)
                .frame(width: 20)

            Text(feedback.message)
                .font(ApexTheme.Typography.callout)
                .foregroundColor(ApexTheme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Severity Sort Order Extension

extension FormFeedback.Severity {
    var sortOrder: Int {
        switch self {
        case .critical: return 0
        case .warning: return 1
        case .info: return 2
        case .success: return 3
        }
    }
}

// MARK: - Preview

#Preview {
    FormFeedbackSummaryView(
        summary: FeedbackSummary(
            totalReps: 5,
            criticalCount: 2,
            warningCount: 3,
            successCount: 4,
            infoCount: 1,
            allFeedback: [
                TimestampedFeedback(
                    feedback: FormFeedback(type: .alignment, message: "Knees caving in - push them out", severity: .critical),
                    timestamp: Date(),
                    repNumber: 1
                ),
                TimestampedFeedback(
                    feedback: FormFeedback(type: .depth, message: "Good depth - at parallel", severity: .info),
                    timestamp: Date(),
                    repNumber: 2
                ),
                TimestampedFeedback(
                    feedback: FormFeedback(type: .depth, message: "Excellent depth!", severity: .success),
                    timestamp: Date(),
                    repNumber: 3
                )
            ]
        ),
        exerciseName: "Front Squat"
    )
}

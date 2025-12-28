import SwiftUI
import SwiftData
import Charts

struct InsightsView: View {
    @Query(sort: \WorkoutSession.timestamp, order: .reverse) private var sessions: [WorkoutSession]

    var body: some View {
        NavigationStack {
            ZStack {
                ApexTheme.trueBlack.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: ApexTheme.Spacing.xl) {
                        // Header
                        VStack(alignment: .leading, spacing: ApexTheme.Spacing.sm) {
                            Text("Insights")
                                .font(ApexTheme.Typography.largeTitle)
                                .foregroundColor(ApexTheme.electricAmber)
                                .fontWeight(.black)

                            Text("Track your progress")
                                .font(ApexTheme.Typography.subheadline)
                                .foregroundColor(ApexTheme.textSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, ApexTheme.Spacing.lg)
                        .padding(.top, ApexTheme.Spacing.md)

                        // Stats Overview
                        statsOverview

                        // 1RM Progression Chart
                        oneRMChart

                        // Volume Chart
                        volumeChart

                        // Recent Sessions
                        recentSessionsList
                    }
                    .padding(.bottom, ApexTheme.Spacing.xl)
                }
            }
            .navigationBarHidden(true)
        }
    }

    // MARK: - Stats Overview
    @ViewBuilder
    private var statsOverview: some View {
        HStack(spacing: ApexTheme.Spacing.md) {
            StatCard(
                title: "Total Workouts",
                value: "\(completedSessionsCount)",
                icon: "figure.strengthtraining.traditional"
            )

            StatCard(
                title: "Total Volume",
                value: "\(Int(totalVolume))lbs",
                icon: "scalemass.fill"
            )
        }
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }

    private var completedSessionsCount: Int {
        sessions.filter { $0.isCompleted }.count
    }

    private var totalVolume: Double {
        sessions.filter { $0.isCompleted }.reduce(0) { $0 + $1.totalVolume }
    }

    // MARK: - 1RM Chart
    @ViewBuilder
    private var oneRMChart: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Spacing.md) {
            Text("Estimated 1RM Progress")
                .font(ApexTheme.Typography.title3)
                .foregroundColor(ApexTheme.textPrimary)
                .padding(.horizontal, ApexTheme.Spacing.lg)

            VStack(alignment: .leading, spacing: ApexTheme.Spacing.sm) {
                Text("SQUAT, BENCH, DEADLIFT")
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.textSecondary)
                    .fontWeight(.bold)

                if sessions.isEmpty {
                    placeholderChart(message: "Complete workouts to see 1RM progress")
                } else {
                    // Placeholder for actual chart
                    // In production, calculate 1RM from set logs
                    ZStack {
                        RoundedRectangle(cornerRadius: ApexTheme.CornerRadius.md)
                            .fill(ApexTheme.darkGray)
                            .frame(height: 200)

                        VStack(spacing: ApexTheme.Spacing.sm) {
                            Image(systemName: "chart.line.uptrend.xyaxis")
                                .font(.system(size: 48))
                                .foregroundColor(ApexTheme.electricAmber.opacity(0.3))

                            Text("1RM tracking coming soon")
                                .font(ApexTheme.Typography.subheadline)
                                .foregroundColor(ApexTheme.textSecondary)
                        }
                    }
                }
            }
            .padding(ApexTheme.Spacing.lg)
            .background(ApexTheme.mediumGray)
            .cornerRadius(ApexTheme.CornerRadius.lg)
            .padding(.horizontal, ApexTheme.Spacing.lg)
        }
    }

    // MARK: - Volume Chart
    @ViewBuilder
    private var volumeChart: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Spacing.md) {
            Text("Training Volume")
                .font(ApexTheme.Typography.title3)
                .foregroundColor(ApexTheme.textPrimary)
                .padding(.horizontal, ApexTheme.Spacing.lg)

            VStack(alignment: .leading, spacing: ApexTheme.Spacing.sm) {
                Text("TOTAL TONNAGE PER SESSION")
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.textSecondary)
                    .fontWeight(.bold)

                if sessions.filter({ $0.isCompleted }).isEmpty {
                    placeholderChart(message: "Complete workouts to see volume trends")
                } else {
                    Chart {
                        ForEach(Array(sessions.filter { $0.isCompleted }.prefix(10).enumerated()), id: \.element.id) { index, session in
                            BarMark(
                                x: .value("Session", "W\(10 - index)"),
                                y: .value("Volume", session.totalVolume)
                            )
                            .foregroundStyle(ApexTheme.electricAmber)
                            .cornerRadius(4)
                        }
                    }
                    .frame(height: 200)
                    .chartXAxis {
                        AxisMarks(preset: .aligned) { _ in
                            AxisValueLabel()
                                .foregroundStyle(ApexTheme.textSecondary)
                        }
                    }
                    .chartYAxis {
                        AxisMarks { _ in
                            AxisValueLabel()
                                .foregroundStyle(ApexTheme.textSecondary)
                        }
                    }
                }
            }
            .padding(ApexTheme.Spacing.lg)
            .background(ApexTheme.mediumGray)
            .cornerRadius(ApexTheme.CornerRadius.lg)
            .padding(.horizontal, ApexTheme.Spacing.lg)
        }
    }

    // MARK: - Recent Sessions
    @ViewBuilder
    private var recentSessionsList: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Spacing.md) {
            Text("Recent Sessions")
                .font(ApexTheme.Typography.title3)
                .foregroundColor(ApexTheme.textPrimary)
                .padding(.horizontal, ApexTheme.Spacing.lg)

            ForEach(sessions.prefix(5)) { session in
                SessionRowView(session: session)
            }
        }
    }

    private func placeholderChart(message: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: ApexTheme.CornerRadius.md)
                .fill(ApexTheme.darkGray)
                .frame(height: 200)

            VStack(spacing: ApexTheme.Spacing.sm) {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 48))
                    .foregroundColor(ApexTheme.electricAmber.opacity(0.3))

                Text(message)
                    .font(ApexTheme.Typography.subheadline)
                    .foregroundColor(ApexTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, ApexTheme.Spacing.lg)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: ApexTheme.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(ApexTheme.electricAmber)

            VStack(spacing: 4) {
                Text(value)
                    .font(ApexTheme.Typography.title2)
                    .foregroundColor(ApexTheme.textPrimary)
                    .fontWeight(.bold)

                Text(title)
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(ApexTheme.Spacing.lg)
        .background(ApexTheme.darkGray)
        .cornerRadius(ApexTheme.CornerRadius.lg)
    }
}

struct SessionRowView: View {
    let session: WorkoutSession

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(session.workout?.name ?? "Unknown Workout")
                    .font(ApexTheme.Typography.callout)
                    .foregroundColor(ApexTheme.textPrimary)

                Text(session.timestamp.formatted(date: .abbreviated, time: .shortened))
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.textSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("\(Int(session.totalVolume))lbs")
                    .font(ApexTheme.Typography.callout)
                    .foregroundColor(ApexTheme.electricAmber)
                    .fontWeight(.semibold)

                if session.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
        }
        .padding(ApexTheme.Spacing.md)
        .background(ApexTheme.darkGray)
        .cornerRadius(ApexTheme.CornerRadius.md)
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }
}

#Preview {
    InsightsView()
        .modelContainer(for: [Exercise.self, WorkoutSeries.self, WorkoutSession.self, SetLog.self])
}

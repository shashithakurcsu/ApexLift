import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WorkoutSeries.seriesNumber) private var allSeries: [WorkoutSeries]
    @Query(sort: \WorkoutSession.timestamp, order: .reverse) private var recentSessions: [WorkoutSession]

    var body: some View {
        NavigationStack {
            ZStack {
                ApexTheme.trueBlack.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: ApexTheme.Spacing.lg) {
                        // Header
                        VStack(alignment: .leading, spacing: ApexTheme.Spacing.sm) {
                            Text("APEX LIFT")
                                .font(ApexTheme.Typography.largeTitle)
                                .foregroundColor(ApexTheme.electricAmber)
                                .fontWeight(.black)

                            Text("6-Month Progressive Program")
                                .font(ApexTheme.Typography.subheadline)
                                .foregroundColor(ApexTheme.textSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, ApexTheme.Spacing.lg)
                        .padding(.top, ApexTheme.Spacing.md)

                        // Activity Heatmap
                        ActivityHeatmapView(sessions: recentSessions)
                            .padding(.horizontal, ApexTheme.Spacing.lg)

                        // Series Cards
                        VStack(spacing: ApexTheme.Spacing.md) {
                            Text("Training Series")
                                .font(ApexTheme.Typography.title3)
                                .foregroundColor(ApexTheme.textPrimary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, ApexTheme.Spacing.lg)

                            ForEach(allSeries) { series in
                                NavigationLink(destination: SeriesDetailView(series: series)) {
                                    SeriesCardView(series: series)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.bottom, ApexTheme.Spacing.xl)
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
}

struct SeriesCardView: View {
    let series: WorkoutSeries

    var body: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Spacing.md) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("MONTH \(series.monthNumber)")
                        .font(ApexTheme.Typography.caption)
                        .foregroundColor(ApexTheme.electricAmber)
                        .fontWeight(.bold)

                    Text(series.title)
                        .font(ApexTheme.Typography.title2)
                        .foregroundColor(ApexTheme.textPrimary)
                        .fontWeight(.bold)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(ApexTheme.electricAmber)
                    .font(.system(size: 20, weight: .semibold))
            }

            // Goal
            Text(series.goal)
                .font(ApexTheme.Typography.callout)
                .foregroundColor(ApexTheme.textSecondary)
                .lineLimit(2)

            // Stats
            HStack(spacing: ApexTheme.Spacing.lg) {
                StatPill(icon: "clock.fill", text: restTimeDisplay)
                StatPill(icon: "flame.fill", text: series.logicType.rawValue.capitalized)
            }
        }
        .padding(ApexTheme.Spacing.lg)
        .background(ApexTheme.darkGray)
        .cornerRadius(ApexTheme.CornerRadius.lg)
        .overlay(
            RoundedRectangle(cornerRadius: ApexTheme.CornerRadius.lg)
                .stroke(ApexTheme.mediumGray, lineWidth: 1)
        )
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }

    private var restTimeDisplay: String {
        if let circuitRest = series.circuitRestSeconds, circuitRest > 0 {
            return "\(circuitRest)s circuit"
        } else if let supersetRest = series.supersetRestSeconds {
            return "\(supersetRest)s rest"
        } else {
            return "\(series.defaultRestSeconds)s rest"
        }
    }
}

struct StatPill: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12))
            Text(text)
                .font(ApexTheme.Typography.caption)
        }
        .foregroundColor(ApexTheme.textSecondary)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(ApexTheme.mediumGray)
        .cornerRadius(ApexTheme.CornerRadius.sm)
    }
}

#Preview {
    DashboardView()
        .modelContainer(for: [Exercise.self, WorkoutSeries.self, WorkoutSession.self, SetLog.self])
}

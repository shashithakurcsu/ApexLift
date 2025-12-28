import SwiftUI
import SwiftData

struct TrainingView: View {
    @Query(sort: \WorkoutSeries.seriesNumber) private var allSeries: [WorkoutSeries]
    @Query(sort: \WorkoutSession.timestamp, order: .reverse) private var sessions: [WorkoutSession]

    var body: some View {
        NavigationStack {
            ZStack {
                ApexTheme.trueBlack.ignoresSafeArea()

                VStack(spacing: ApexTheme.Spacing.xl) {
                    // Header
                    VStack(alignment: .leading, spacing: ApexTheme.Spacing.sm) {
                        Text("Training")
                            .font(ApexTheme.Typography.largeTitle)
                            .foregroundColor(ApexTheme.electricAmber)
                            .fontWeight(.black)

                        Text("Select your workout to begin")
                            .font(ApexTheme.Typography.subheadline)
                            .foregroundColor(ApexTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, ApexTheme.Spacing.lg)

                    // Quick Start - Recent or Recommended
                    if let lastSession = sessions.first(where: { !$0.isCompleted }),
                       let workout = lastSession.workout {
                        QuickStartCard(workout: workout, title: "Continue Session")
                            .padding(.horizontal, ApexTheme.Spacing.lg)
                    } else if let recommendedWorkout = getRecommendedWorkout() {
                        QuickStartCard(workout: recommendedWorkout, title: "Recommended Next")
                            .padding(.horizontal, ApexTheme.Spacing.lg)
                    }

                    // All Series
                    ScrollView {
                        VStack(spacing: ApexTheme.Spacing.md) {
                            ForEach(allSeries) { series in
                                SeriesQuickAccessView(series: series)
                            }
                        }
                        .padding(.bottom, ApexTheme.Spacing.xl)
                    }
                }
                .padding(.top, ApexTheme.Spacing.md)
            }
            .navigationBarHidden(true)
        }
    }

    private func getRecommendedWorkout() -> Workout? {
        // Simple logic: return first workout from first series
        return allSeries.first?.workouts?.first
    }
}

struct QuickStartCard: View {
    let workout: Workout
    let title: String

    var body: some View {
        NavigationLink(destination: ActiveLiftView(workout: workout, series: workout.series ?? WorkoutSeries(seriesNumber: 1, title: "Unknown", seriesType: .foundation, logicType: .standard, monthNumber: 1, defaultRestSeconds: 120, strategyDescription: "", goal: ""))) {
            VStack(alignment: .leading, spacing: ApexTheme.Spacing.md) {
                Text(title.uppercased())
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.electricAmber)
                    .fontWeight(.bold)

                Text(workout.name)
                    .font(ApexTheme.Typography.title2)
                    .foregroundColor(ApexTheme.textPrimary)
                    .fontWeight(.bold)

                HStack {
                    Spacer()
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 64))
                        .foregroundColor(ApexTheme.electricAmber)
                    Spacer()
                }
            }
            .padding(ApexTheme.Spacing.xl)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [ApexTheme.darkGray, ApexTheme.mediumGray]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(ApexTheme.CornerRadius.lg)
            .overlay(
                RoundedRectangle(cornerRadius: ApexTheme.CornerRadius.lg)
                    .stroke(ApexTheme.electricAmber, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SeriesQuickAccessView: View {
    let series: WorkoutSeries

    var body: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Spacing.md) {
            HStack {
                Text("Month \(series.monthNumber): \(series.title)")
                    .font(ApexTheme.Typography.headline)
                    .foregroundColor(ApexTheme.textPrimary)

                Spacer()

                NavigationLink(destination: SeriesDetailView(series: series)) {
                    Image(systemName: "chevron.right")
                        .foregroundColor(ApexTheme.electricAmber)
                }
            }

            if let workouts = series.workouts?.sorted(by: { $0.workoutNumber < $1.workoutNumber }) {
                HStack(spacing: ApexTheme.Spacing.sm) {
                    ForEach(workouts) { workout in
                        NavigationLink(destination: ActiveLiftView(workout: workout, series: series)) {
                            Text("W\(workout.workoutNumber)")
                                .font(ApexTheme.Typography.caption)
                                .fontWeight(.bold)
                                .foregroundColor(ApexTheme.trueBlack)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(ApexTheme.electricAmber)
                                .cornerRadius(ApexTheme.CornerRadius.sm)
                        }
                    }
                }
            }
        }
        .padding(ApexTheme.Spacing.lg)
        .background(ApexTheme.darkGray)
        .cornerRadius(ApexTheme.CornerRadius.md)
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }
}

#Preview {
    TrainingView()
        .modelContainer(for: [Exercise.self, WorkoutSeries.self, WorkoutSession.self, SetLog.self])
}

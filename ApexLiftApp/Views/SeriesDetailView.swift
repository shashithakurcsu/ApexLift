import SwiftUI
import SwiftData

struct SeriesDetailView: View {
    let series: WorkoutSeries
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ZStack {
            ApexTheme.trueBlack.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: ApexTheme.Spacing.xl) {
                    // Header
                    VStack(alignment: .leading, spacing: ApexTheme.Spacing.sm) {
                        Text("MONTH \(series.monthNumber)")
                            .font(ApexTheme.Typography.caption)
                            .foregroundColor(ApexTheme.electricAmber)
                            .fontWeight(.bold)

                        Text(series.title)
                            .font(ApexTheme.Typography.largeTitle)
                            .foregroundColor(ApexTheme.textPrimary)
                            .fontWeight(.black)

                        Text(series.goal)
                            .font(ApexTheme.Typography.body)
                            .foregroundColor(ApexTheme.textSecondary)
                    }
                    .padding(.horizontal, ApexTheme.Spacing.lg)

                    // Strategy
                    VStack(alignment: .leading, spacing: ApexTheme.Spacing.sm) {
                        Text("Training Strategy")
                            .font(ApexTheme.Typography.headline)
                            .foregroundColor(ApexTheme.textPrimary)

                        Text(series.strategyDescription)
                            .font(ApexTheme.Typography.callout)
                            .foregroundColor(ApexTheme.textSecondary)
                    }
                    .padding(ApexTheme.Spacing.lg)
                    .background(ApexTheme.darkGray)
                    .cornerRadius(ApexTheme.CornerRadius.md)
                    .padding(.horizontal, ApexTheme.Spacing.lg)

                    // Workouts List
                    VStack(alignment: .leading, spacing: ApexTheme.Spacing.md) {
                        Text("Workouts")
                            .font(ApexTheme.Typography.title3)
                            .foregroundColor(ApexTheme.textPrimary)
                            .padding(.horizontal, ApexTheme.Spacing.lg)

                        if let workouts = series.workouts?.sorted(by: { $0.workoutNumber < $1.workoutNumber }) {
                            ForEach(workouts) { workout in
                                NavigationLink(destination: ActiveLiftView(workout: workout, series: series)) {
                                    WorkoutRowView(workout: workout)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                }
                .padding(.vertical, ApexTheme.Spacing.lg)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(series.title)
                    .font(ApexTheme.Typography.headline)
                    .foregroundColor(ApexTheme.textPrimary)
            }
        }
        .toolbarBackground(ApexTheme.darkGray, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

struct WorkoutRowView: View {
    let workout: Workout

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(workout.name)
                    .font(ApexTheme.Typography.headline)
                    .foregroundColor(ApexTheme.textPrimary)

                if let exercises = workout.exercises {
                    Text("\(exercises.count) exercises")
                        .font(ApexTheme.Typography.caption)
                        .foregroundColor(ApexTheme.textSecondary)
                }
            }

            Spacer()

            Image(systemName: "play.circle.fill")
                .font(.system(size: 32))
                .foregroundColor(ApexTheme.electricAmber)
        }
        .padding(ApexTheme.Spacing.lg)
        .background(ApexTheme.darkGray)
        .cornerRadius(ApexTheme.CornerRadius.md)
        .overlay(
            RoundedRectangle(cornerRadius: ApexTheme.CornerRadius.md)
                .stroke(ApexTheme.mediumGray, lineWidth: 1)
        )
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }
}

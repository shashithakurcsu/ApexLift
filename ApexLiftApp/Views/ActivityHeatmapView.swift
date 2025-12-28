import SwiftUI

struct ActivityHeatmapView: View {
    let sessions: [WorkoutSession]

    private let columns = 7 // Days of the week
    private let rows = 12 // ~3 months of history

    var body: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Spacing.md) {
            Text("Activity")
                .font(ApexTheme.Typography.title3)
                .foregroundColor(ApexTheme.textPrimary)

            // Heatmap Grid
            VStack(spacing: 4) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: 4) {
                        ForEach(0..<columns, id: \.self) { col in
                            let dayOffset = (row * columns) + col
                            let intensity = intensityForDay(daysAgo: dayOffset)
                            HeatmapCell(intensity: intensity)
                        }
                    }
                }
            }

            // Legend
            HStack {
                Text("Less")
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.textSecondary)

                HStack(spacing: 4) {
                    ForEach(0..<5) { level in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(colorForIntensity(Double(level) / 4.0))
                            .frame(width: 12, height: 12)
                    }
                }

                Text("More")
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.textSecondary)
            }
            .padding(.top, ApexTheme.Spacing.sm)
        }
        .padding(ApexTheme.Spacing.lg)
        .background(ApexTheme.darkGray)
        .cornerRadius(ApexTheme.CornerRadius.lg)
    }

    private func intensityForDay(daysAgo: Int) -> Double {
        let targetDate = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date()) ?? Date()
        let startOfDay = Calendar.current.startOfDay(for: targetDate)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay) ?? startOfDay

        let sessionsOnDay = sessions.filter { session in
            session.timestamp >= startOfDay && session.timestamp < endOfDay && session.isCompleted
        }

        if sessionsOnDay.isEmpty {
            return 0.0
        } else if sessionsOnDay.count == 1 {
            return 0.5
        } else {
            return 1.0
        }
    }

    private func colorForIntensity(_ intensity: Double) -> Color {
        if intensity == 0 {
            return ApexTheme.mediumGray
        } else if intensity < 0.5 {
            return ApexTheme.electricAmber.opacity(0.3)
        } else if intensity < 0.8 {
            return ApexTheme.electricAmber.opacity(0.6)
        } else {
            return ApexTheme.electricAmber
        }
    }
}

struct HeatmapCell: View {
    let intensity: Double

    var body: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(colorForIntensity(intensity))
            .frame(width: 12, height: 12)
    }

    private func colorForIntensity(_ intensity: Double) -> Color {
        if intensity == 0 {
            return ApexTheme.mediumGray
        } else if intensity < 0.5 {
            return ApexTheme.electricAmber.opacity(0.3)
        } else if intensity < 0.8 {
            return ApexTheme.electricAmber.opacity(0.6)
        } else {
            return ApexTheme.electricAmber
        }
    }
}

#Preview {
    ActivityHeatmapView(sessions: [])
        .background(ApexTheme.trueBlack)
}

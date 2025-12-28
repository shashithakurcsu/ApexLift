import SwiftUI
import SwiftData

struct ActiveLiftView: View {
    let workout: Workout
    let series: WorkoutSeries

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var engine: WorkoutEngine
    @State private var showFormGuide = false
    @State private var selectedExerciseIndex: Int = 0

    init(workout: Workout, series: WorkoutSeries) {
        self.workout = workout
        self.series = series
        _engine = State(initialValue: WorkoutEngine(workout: workout, series: series))
        _selectedExerciseIndex = State(initialValue: 0)
    }

    var body: some View {
        ZStack {
            ApexTheme.trueBlack.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                header

                if engine.isResting {
                    // Rest Timer Screen
                    restTimerView
                } else {
                    // Swipeable Exercise Pages
                    TabView(selection: $selectedExerciseIndex) {
                        ForEach(Array(engine.exercises.enumerated()), id: \.element.id) { index, exercise in
                            ScrollView {
                                VStack(spacing: ApexTheme.Spacing.xl) {
                                    // Current/Preview indicator
                                    if index == engine.currentExerciseIndex {
                                        Text("ACTIVE EXERCISE")
                                            .font(ApexTheme.Typography.caption)
                                            .foregroundColor(ApexTheme.electricAmber)
                                            .fontWeight(.bold)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 8)
                                            .background(ApexTheme.electricAmber.opacity(0.2))
                                            .cornerRadius(ApexTheme.CornerRadius.sm)
                                    } else if index > engine.currentExerciseIndex {
                                        Text("UPCOMING")
                                            .font(ApexTheme.Typography.caption)
                                            .foregroundColor(ApexTheme.textSecondary)
                                            .fontWeight(.bold)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 8)
                                            .background(ApexTheme.mediumGray)
                                            .cornerRadius(ApexTheme.CornerRadius.sm)
                                    } else {
                                        Text("COMPLETED")
                                            .font(ApexTheme.Typography.caption)
                                            .foregroundColor(.green)
                                            .fontWeight(.bold)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 8)
                                            .background(Color.green.opacity(0.2))
                                            .cornerRadius(ApexTheme.CornerRadius.sm)
                                    }

                                    // Exercise Info
                                    exerciseInfoSection(for: exercise, at: index)

                                    // Tempo Display
                                    tempoSection(for: exercise)

                                    // Only show input and ghost data for current exercise
                                    if index == engine.currentExerciseIndex {
                                        // Ghost Data
                                        if engine.ghostWeight != nil || engine.ghostReps != nil {
                                            ghostDataSection
                                        }

                                        // Input Section
                                        inputSection

                                        // Log Set Button
                                        logSetButton
                                    } else {
                                        // Preview info for other exercises
                                        exercisePreviewInfo(for: exercise)
                                    }
                                }
                                .padding(.vertical, ApexTheme.Spacing.xl)
                            }
                            .tag(index)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .always))
                    .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
                    .onChange(of: engine.currentExerciseIndex) { oldValue, newValue in
                        // Auto-scroll to current exercise when it changes
                        selectedExerciseIndex = newValue
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(workout.name)
                    .font(ApexTheme.Typography.headline)
                    .foregroundColor(ApexTheme.textPrimary)
            }
        }
        .toolbarBackground(ApexTheme.darkGray, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear {
            if engine.session == nil {
                engine.startSession(modelContext: modelContext)
            }
        }
        .sheet(isPresented: $showFormGuide) {
            if let currentExercise = engine.currentExercise {
                EnhancedFormGuideView(
                    exercise: currentExercise,
                    isVShapeSeries: series.seriesType == .vShapeHypertrophy
                )
            }
        }
    }

    // MARK: - Header
    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("MONTH \(series.monthNumber)")
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.electricAmber)
                    .fontWeight(.bold)

                Text(series.title)
                    .font(ApexTheme.Typography.subheadline)
                    .foregroundColor(ApexTheme.textSecondary)
            }

            Spacer()

            Text("Set \(engine.currentSet)/\(engine.targetSets)")
                .font(ApexTheme.Typography.headline)
                .foregroundColor(ApexTheme.electricAmber)
        }
        .padding(ApexTheme.Spacing.lg)
        .background(ApexTheme.darkGray)
    }

    // MARK: - Exercise Info
    @ViewBuilder
    private func exerciseInfoSection(for exercise: WorkoutExercise, at index: Int) -> some View {
        VStack(spacing: ApexTheme.Spacing.md) {
            // Exercise Label (1A, 1B, etc.)
            Text(exercise.exerciseLabel)
                .font(ApexTheme.Typography.setCounter)
                .foregroundColor(ApexTheme.electricAmber)
                .fontWeight(.black)

            // Exercise Name
            Text(exercise.exercise?.name ?? "Unknown")
                .font(ApexTheme.Typography.exerciseTitle)
                .foregroundColor(ApexTheme.textPrimary)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)

            // Form Guide Button
            Button(action: { showFormGuide = true }) {
                HStack {
                    Image(systemName: "info.circle.fill")
                    Text("Form Guide")
                }
                .font(ApexTheme.Typography.callout)
                .foregroundColor(ApexTheme.electricAmber)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(ApexTheme.mediumGray)
                .cornerRadius(ApexTheme.CornerRadius.sm)
            }
        }
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }

    // MARK: - Tempo Section
    @ViewBuilder
    private func tempoSection(for exercise: WorkoutExercise) -> some View {
        VStack(spacing: ApexTheme.Spacing.sm) {
            Text("TEMPO")
                .font(ApexTheme.Typography.caption)
                .foregroundColor(ApexTheme.textSecondary)
                .fontWeight(.bold)

            HStack(spacing: 8) {
                ForEach(Array(exercise.tempo.enumerated()), id: \.offset) { index, char in
                    Text(String(char))
                        .font(ApexTheme.Typography.tempoDisplay)
                        .foregroundColor(ApexTheme.electricAmber)
                        .fontWeight(.black)
                        .frame(width: 60, height: 80)
                        .background(ApexTheme.darkGray)
                        .cornerRadius(ApexTheme.CornerRadius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: ApexTheme.CornerRadius.md)
                                .stroke(ApexTheme.mediumGray, lineWidth: 2)
                        )
                }
            }

            // Tempo legend
            HStack(spacing: 20) {
                TempoLegendItem(label: "ECC", index: 0)
                TempoLegendItem(label: "BTM", index: 1)
                TempoLegendItem(label: "CON", index: 2)
                TempoLegendItem(label: "TOP", index: 3)
            }
            .padding(.top, ApexTheme.Spacing.sm)
        }
        .padding(ApexTheme.Spacing.lg)
        .background(ApexTheme.mediumGray)
        .cornerRadius(ApexTheme.CornerRadius.lg)
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }

    // MARK: - Ghost Data
    private var ghostDataSection: some View {
        VStack(spacing: ApexTheme.Spacing.sm) {
            Text("LAST PERFORMANCE")
                .font(ApexTheme.Typography.caption)
                .foregroundColor(ApexTheme.textSecondary)
                .fontWeight(.bold)

            HStack(spacing: ApexTheme.Spacing.xl) {
                if let weight = engine.ghostWeight {
                    VStack(spacing: 4) {
                        Text("\(Int(weight))")
                            .font(ApexTheme.Typography.title1)
                            .foregroundColor(ApexTheme.electricAmber.opacity(0.6))
                        Text("lbs")
                            .font(ApexTheme.Typography.caption)
                            .foregroundColor(ApexTheme.textSecondary)
                    }
                }

                if let reps = engine.ghostReps {
                    VStack(spacing: 4) {
                        Text("\(reps)")
                            .font(ApexTheme.Typography.title1)
                            .foregroundColor(ApexTheme.electricAmber.opacity(0.6))
                        Text("reps")
                            .font(ApexTheme.Typography.caption)
                            .foregroundColor(ApexTheme.textSecondary)
                    }
                }
            }
        }
        .padding(ApexTheme.Spacing.lg)
        .background(ApexTheme.darkGray)
        .cornerRadius(ApexTheme.CornerRadius.md)
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }

    // MARK: - Input Section
    private var inputSection: some View {
        HStack(spacing: ApexTheme.Spacing.lg) {
            // Weight Input
            VStack(alignment: .leading, spacing: ApexTheme.Spacing.sm) {
                Text("WEIGHT (LBS)")
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.textSecondary)
                    .fontWeight(.bold)

                TextField("0", text: $engine.weight)
                    .font(ApexTheme.Typography.title1)
                    .foregroundColor(ApexTheme.textPrimary)
                    .keyboardType(.decimalPad)
                    .padding(ApexTheme.Spacing.lg)
                    .background(ApexTheme.darkGray)
                    .cornerRadius(ApexTheme.CornerRadius.md)
            }

            // Reps Input
            VStack(alignment: .leading, spacing: ApexTheme.Spacing.sm) {
                Text("REPS")
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.textSecondary)
                    .fontWeight(.bold)

                TextField("\(engine.targetReps)", text: $engine.reps)
                    .font(ApexTheme.Typography.title1)
                    .foregroundColor(ApexTheme.textPrimary)
                    .keyboardType(.numberPad)
                    .padding(ApexTheme.Spacing.lg)
                    .background(ApexTheme.darkGray)
                    .cornerRadius(ApexTheme.CornerRadius.md)
            }
        }
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }

    // MARK: - Log Set Button
    private var logSetButton: some View {
        Button(action: {
            engine.logSet(modelContext: modelContext)
        }) {
            Text("Complete Set & Start Rest")
                .font(ApexTheme.Typography.headline)
                .foregroundColor(ApexTheme.trueBlack)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity)
                .padding(ApexTheme.Spacing.lg)
                .background(ApexTheme.electricAmber)
                .cornerRadius(ApexTheme.CornerRadius.md)
        }
        .disabled(engine.weight.isEmpty || engine.reps.isEmpty)
        .opacity((engine.weight.isEmpty || engine.reps.isEmpty) ? 0.5 : 1.0)
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }

    // MARK: - Rest Timer View
    private var restTimerView: some View {
        VStack(spacing: ApexTheme.Spacing.xl) {
            Spacer()

            Text("REST")
                .font(ApexTheme.Typography.caption)
                .foregroundColor(ApexTheme.textSecondary)
                .fontWeight(.bold)

            Text("\(engine.restTimeRemaining)")
                .font(.system(size: 120, weight: .black, design: .rounded))
                .foregroundColor(ApexTheme.electricAmber)

            Text("seconds")
                .font(ApexTheme.Typography.title3)
                .foregroundColor(ApexTheme.textSecondary)

            Spacer()

            // Next Exercise Preview
            VStack(spacing: ApexTheme.Spacing.sm) {
                Text("NEXT")
                    .font(ApexTheme.Typography.caption)
                    .foregroundColor(ApexTheme.textSecondary)
                    .fontWeight(.bold)

                Text(engine.currentExerciseName)
                    .font(ApexTheme.Typography.headline)
                    .foregroundColor(ApexTheme.textPrimary)

                Text("Set \(engine.currentSet)/\(engine.targetSets)")
                    .font(ApexTheme.Typography.subheadline)
                    .foregroundColor(ApexTheme.textSecondary)
            }
            .padding(ApexTheme.Spacing.lg)
            .background(ApexTheme.darkGray)
            .cornerRadius(ApexTheme.CornerRadius.md)

            // Skip Rest Button
            Button(action: {
                engine.skipRest()
            }) {
                Text("Skip Rest")
                    .font(ApexTheme.Typography.headline)
                    .foregroundColor(ApexTheme.electricAmber)
                    .padding(ApexTheme.Spacing.lg)
                    .frame(maxWidth: .infinity)
                    .background(ApexTheme.mediumGray)
                    .cornerRadius(ApexTheme.CornerRadius.md)
            }
            .padding(.horizontal, ApexTheme.Spacing.lg)

            Spacer()
        }
    }

    // MARK: - Exercise Preview
    @ViewBuilder
    private func exercisePreviewInfo(for exercise: WorkoutExercise) -> some View {
        VStack(alignment: .leading, spacing: ApexTheme.Spacing.md) {
            Text("WORKOUT DETAILS")
                .font(ApexTheme.Typography.caption)
                .foregroundColor(ApexTheme.textSecondary)
                .fontWeight(.bold)

            HStack(spacing: ApexTheme.Spacing.xl) {
                VStack(spacing: 4) {
                    Text("\(exercise.sets)")
                        .font(ApexTheme.Typography.title1)
                        .foregroundColor(ApexTheme.textPrimary)
                    Text("Sets")
                        .font(ApexTheme.Typography.caption)
                        .foregroundColor(ApexTheme.textSecondary)
                }

                VStack(spacing: 4) {
                    Text("\(exercise.reps)")
                        .font(ApexTheme.Typography.title1)
                        .foregroundColor(ApexTheme.textPrimary)
                    Text("Reps")
                        .font(ApexTheme.Typography.caption)
                        .foregroundColor(ApexTheme.textSecondary)
                }

                VStack(spacing: 4) {
                    Text("\(exercise.restSeconds)s")
                        .font(ApexTheme.Typography.title1)
                        .foregroundColor(ApexTheme.textPrimary)
                    Text("Rest")
                        .font(ApexTheme.Typography.caption)
                        .foregroundColor(ApexTheme.textSecondary)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(ApexTheme.Spacing.lg)
        .background(ApexTheme.darkGray)
        .cornerRadius(ApexTheme.CornerRadius.md)
        .padding(.horizontal, ApexTheme.Spacing.lg)
    }
}

struct TempoLegendItem: View {
    let label: String
    let index: Int

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(ApexTheme.Typography.caption)
                .foregroundColor(ApexTheme.textSecondary)
        }
    }
}

#Preview {
    ActiveLiftView(
        workout: Workout(name: "Test Workout", workoutNumber: 1),
        series: WorkoutSeries(
            seriesNumber: 1,
            title: "Foundation",
            seriesType: .foundation,
            logicType: .standard,
            monthNumber: 1,
            defaultRestSeconds: 120,
            strategyDescription: "Test",
            goal: "Test goal"
        )
    )
    .modelContainer(for: [Exercise.self, WorkoutSeries.self, WorkoutSession.self, SetLog.self])
}

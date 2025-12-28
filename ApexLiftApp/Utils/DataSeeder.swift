import Foundation
import SwiftData

@MainActor
class DataSeeder {
    static func seedDatabase(modelContext: ModelContext) {
        // Check if data already exists
        let descriptor = FetchDescriptor<WorkoutSeries>()
        let existingSeries = try? modelContext.fetch(descriptor)

        if existingSeries?.isEmpty == false {
            print("Database already seeded")
            return
        }

        print("Seeding database with workout data...")

        // Create all exercises first
        let exercises = createExercises(modelContext: modelContext)

        // Create all 6 series with their workouts
        createMonth1Foundation(modelContext: modelContext, exercises: exercises)
        createMonth2GiantSets(modelContext: modelContext, exercises: exercises)
        createMonth3Finishers(modelContext: modelContext, exercises: exercises)
        createMonth4Power(modelContext: modelContext, exercises: exercises)
        createMonth5Density(modelContext: modelContext, exercises: exercises)
        createMonth6VShape(modelContext: modelContext, exercises: exercises)

        try? modelContext.save()
        print("Database seeded successfully!")
    }

    // MARK: - Create Exercises
    static func createExercises(modelContext: ModelContext) -> [String: Exercise] {
        var exerciseDict: [String: Exercise] = [:]

        let exerciseData: [(name: String, category: String, bodyFocus: [String], formCues: [String], tempo: String)] = [
            // Squat variations
            ("Squat", "Legs", ["Quads", "Glutes", "Core"],
             ["Rest bar on back of shoulders, not neck", "Feet slightly wider than shoulder-width", "Squat until thighs parallel to floor", "Drive back up through heels"], "2010"),

            ("Front Squat", "Legs", ["Quads", "Core"],
             ["Rest bar on front of shoulders, elbows forward", "Maintain natural arch in lower back", "Squat until thighs parallel to floor", "Drive back up through heels"], "2010"),

            ("Dumbbell Squat", "Legs", ["Quads", "Glutes"],
             ["Hold dumbbells at sides", "Squat keeping chest upright", "Thighs at least parallel to floor", "Push through heels"], "3010"),

            ("Jump Squat", "Legs", ["Quads", "Glutes", "Power"],
             ["Feet shoulder-width apart", "Squat then explosively jump", "Land softly and go straight into next squat"], "X0X0"),

            // Deadlift variations
            ("Deadlift", "Back", ["Hamstrings", "Glutes", "Back"],
             ["Squat and grip barbell outside knees", "Brace core, retract shoulders", "Keep bar close to body", "Push hips forward as bar passes knees"], "1010"),

            ("Snatch-grip Deadlift", "Back", ["Hamstrings", "Glutes", "Back"],
             ["Wide overhand grip on barbell", "Brace core, retract shoulders", "Keep bar close to body", "Push hips forward"], "1010"),

            ("Straight-leg Romanian Deadlift", "Legs", ["Hamstrings", "Glutes"],
             ["Hold barbell with overhand grip", "Keep legs straight, lean forward from hips", "Lower bar down front of legs", "Reverse to start"], "2010"),

            // Pressing movements
            ("Bench Press", "Chest", ["Pecs", "Triceps", "Shoulders"],
             ["Lie on bench, feet on floor under knees", "Overhand grip shoulder-width apart", "Lower bar to chest", "Drive feet into floor and press up"], "2010"),

            ("Incline Dumbbell Bench Press", "Chest", ["Upper Pecs", "Triceps"],
             ["Lie on 45° incline bench", "Hold dumbbells with overhand grip", "Feet flat on floor", "Lower weights to chest"], "2010"),

            ("Dumbbell Bench Press", "Chest", ["Pecs", "Triceps"],
             ["Lie flat holding dumbbells", "Feet flat, upper back on bench", "Press up without locking elbows", "Lower to chest, elbows out"], "3010"),

            ("Overhead Press", "Shoulders", ["Delts", "Triceps"],
             ["Feet shoulder-width, bar on shoulders", "Grip just wider than shoulders", "Press bar upwards until arms extended", "Lower back to start"], "3010"),

            ("Push Press", "Shoulders", ["Delts", "Triceps", "Legs"],
             ["Bar on upper chest, feet shoulder-width", "Quarter-squat then explosively press up", "Arms fully extended overhead", "Lower to chest"], "2010"),

            ("Dumbbell Overhead Press", "Shoulders", ["Delts", "Triceps"],
             ["Dumbbells at shoulder height", "Brace core, chest upright", "Press up until arms extended", "Lower to shoulders"], "3010"),

            ("Seated Dumbbell Arnold Press", "Shoulders", ["Delts"],
             ["Sit upright, dumbbells at face with palms in", "Press up while rotating hands", "End with palms facing forward", "Reverse to start"], "2010"),

            // Pull-ups and Chin-ups
            ("Pull-up", "Back", ["Lats", "Biceps"],
             ["Overhand grip shoulder-width apart", "Dead hang, arms extended", "Squeeze lats, pull up until chin over bar", "Lower to start"], "2010"),

            ("Chin-up", "Back", ["Lats", "Biceps"],
             ["Underhand grip shoulder-width apart", "Dead hang, arms extended", "Squeeze lats together", "Pull until chin higher than hands"], "2010"),

            ("Hammer-grip Chin-up", "Back", ["Lats", "Biceps"],
             ["Palms facing each other", "Dead hang", "Squeeze lats to pull up", "Chin over hands"], "2010"),

            // Rowing movements
            ("Bent-over Row", "Back", ["Lats", "Rhomboids"],
             ["Bend knees, lean forward from hips", "Overhand grip wider than shoulders", "Pull bar to lower sternum", "Retract shoulder blades"], "2010"),

            ("Reverse-grip Bent-over Row", "Back", ["Lats", "Lower Back"],
             ["Underhand grip wider than shoulders", "Bend knees, lean forward", "Pull bar to chest", "Retract shoulder blades"], "2010"),

            ("Dumbbell Bent-over Row", "Back", ["Lats", "Rhomboids"],
             ["Hold dumbbells, overhand grip", "Bend knees, lean forward", "Pull weights to lower sternum", "Retract shoulder blades"], "3000"),

            // Triceps
            ("Triceps Dip", "Triceps", ["Triceps", "Chest"],
             ["Grip parallel bars, body upright", "Elbows pointing back", "Lower as far as comfortable", "Press up without locking elbows"], "2010"),

            ("Lying EZ-bar Triceps Extension", "Triceps", ["Triceps"],
             ["Lie holding EZ-bar above chest", "Lower bar toward head", "Keep elbows pointing up", "Straighten arms to return"], "2010"),

            // Biceps
            ("EZ-bar Biceps Curl", "Biceps", ["Biceps"],
             ["Stand with EZ-bar, underhand grip", "Elbows tucked in", "Curl up, stop before forearms vertical", "Lower slowly"], "2010"),

            ("Cable Biceps Curl", "Biceps", ["Biceps"],
             ["Stand holding cable handle", "Elbows close to body", "Curl hands toward chin", "Squeeze biceps at top"], "2010"),

            ("Dumbbell Hammer Curl", "Biceps", ["Biceps", "Forearms"],
             ["Dumbbells with palms facing body", "Keep upper arms still", "Curl toward shoulders", "Squeeze biceps at top"], "3000"),

            // Leg exercises
            ("Dumbbell Lunge", "Legs", ["Quads", "Glutes"],
             ["Stand holding dumbbells", "Big step forward", "Lunge until both knees at 90°", "Push off front foot"], "2010"),

            ("Dumbbell Side Lunge", "Legs", ["Quads", "Adductors"],
             ["Hold dumbbells", "Big step to side", "Bend that knee, other leg straight", "Push back to start"], "2000"),

            ("Leg Press", "Legs", ["Quads", "Glutes"],
             ["Sit on machine correctly", "Push through heels to straighten legs", "Pause at top", "Bend legs to return"], "1010"),

            ("Leg Extension", "Legs", ["Quads"],
             ["Sit on machine correctly", "Pad against lower shins", "Straighten legs to lift", "Return to start"], "2010"),

            ("Seated Hamstring Curl", "Legs", ["Hamstrings"],
             ["Sit on machine correctly", "Pad against back of lower calves", "Contract hamstrings to lower", "Return slowly"], "2010"),

            // Chest isolation
            ("Dumbbell Flye", "Chest", ["Pecs"],
             ["Lie flat, dumbbells above chest", "Slight bend in elbows", "Lower weights to sides", "Use chest to raise back up"], "2010"),

            ("Cable Flye", "Chest", ["Pecs"],
             ["Stand between cable machine", "Bring handles together in front", "Squeeze chest"], "3010"),

            ("Dumbbell Pull-over", "Chest", ["Pecs", "Lats"],
             ["Lie on bench, dumbbell over chest", "Slight bend in elbows", "Lower behind head", "Pull back over head"], "2010"),

            // Back isolation
            ("Incline Dumbbell Reverse Flye", "Back", ["Rear Delts", "Upper Back"],
             ["Lie face-down on incline bench", "Hold dumbbells", "Raise to sides, leading with elbows", "Lower slowly"], "2010"),

            ("Standing Cable Reverse Flye", "Back", ["Rear Delts"],
             ["Stand with crossed arms at cable machine", "Handles at shoulder height", "Pull across body until arms extended", "Return slowly"], "2010"),

            ("Cable Face Pull", "Back", ["Rear Delts", "Upper Back"],
             ["Rope handle at high pulley", "Elbows high", "Pull toward face", "Squeeze rear delts"], "2001"),

            // Shoulders
            ("Dumbbell High Pull", "Shoulders", ["Delts", "Traps"],
             ["Hold dumbbells with overhand grip", "Drive elbows up", "Pull weights to chin", "Elbows level with ears"], "2000"),

            ("Dumbbell Lateral Raise", "Shoulders", ["Delts"],
             ["Stand with dumbbells at sides", "Elbows bent 10°", "Raise to shoulder level", "Lower to start"], "2001"),

            ("Dumbbell Upright Row", "Shoulders", ["Delts", "Traps"],
             ["Stand with dumbbells, overhand grip", "Lead with elbows", "Pull to top of chest", "Lower to start"], "2010"),

            ("Dumbbell Shrug", "Shoulders", ["Traps"],
             ["Stand with dumbbells at sides", "Shrug shoulders to ears", "Keep arms straight", "Lower to start"], "2110"),

            // Core
            ("Hanging Leg Raise", "Core", ["Abs"],
             ["Hang from bar, overhand grip", "Legs straight", "Curl legs up until parallel to floor"], "2701"),

            ("Hanging Knee Raise", "Core", ["Abs"],
             ["Hang from bar", "Raise knees until thighs parallel", "Lower slowly"], "2010"),

            ("Gym Ball Pike", "Core", ["Abs"],
             ["Press-up position, shins on ball", "Raise hips, roll ball forward with feet"], "1111"),

            ("Gym Ball Roll-out", "Core", ["Abs"],
             ["Forearms on ball in press-up position", "Roll ball forward", "Roll back to start"], "1111"),

            // Bodyweight
            ("Press-up", "Chest", ["Pecs", "Triceps", "Core"],
             ["Hands shoulder-width", "Body straight", "Lower to 90° elbows", "Press back up"], "2010"),

            ("Box Jump", "Legs", ["Quads", "Power"],
             ["Stand beside box", "Half-squat then explosively jump onto box", "Jump back down"], "X0X0"),

            // Month 1 Foundation specific exercises
            ("Lat Pulldown", "Back", ["Lats", "Biceps"],
             ["Sit at lat pulldown machine", "Grip bar wider than shoulder width", "Pull bar down to upper chest", "Squeeze shoulder blades together"], "2011"),

            ("Cable Straight-Arm Pulldown", "Back", ["Lats"],
             ["Stand facing cable machine with high pulley", "Grip bar with straight arms", "Pull bar down to thighs keeping arms straight", "Control return to top"], "2011"),

            ("Cable Rope Pull", "Back", ["Rear Delts", "Upper Back"],
             ["Stand facing cable machine", "Grip rope attachment", "Pull rope towards face", "Squeeze shoulder blades together"], "2011"),

            ("Cable Lateral Raise", "Shoulders", ["Side Delts"],
             ["Stand sideways to cable machine", "Grip handle with far hand", "Raise arm out to side until parallel to floor", "Lower with control"], "2011"),

            ("Incline Dumbbell Flye", "Chest", ["Upper Pecs"],
             ["Lie on incline bench at 30-45°", "Hold dumbbells above chest", "Lower weights to sides with slight bend in elbows", "Squeeze pecs to bring weights back up"], "2010")
        ]

        for data in exerciseData {
            let exercise = Exercise(
                name: data.name,
                category: data.category,
                bodyMapFocus: data.bodyFocus,
                formCues: data.formCues,
                defaultTempo: data.tempo
            )
            modelContext.insert(exercise)
            exerciseDict[data.name] = exercise
        }

        return exerciseDict
    }

    // MARK: - Month 1: Foundation
    static func createMonth1Foundation(modelContext: ModelContext, exercises: [String: Exercise]) {
        let series = WorkoutSeries(
            seriesNumber: 1,
            title: "Foundation",
            seriesType: .foundation,
            logicType: .superset,
            monthNumber: 1,
            defaultRestSeconds: 90,
            supersetRestSeconds: 30,
            strategyDescription: "Build strength foundation with heavy compounds and superset finishers",
            goal: "Establish strength baseline and build work capacity"
        )
        modelContext.insert(series)

        // Workout 1: Front Squat, Leg Extension, Bench Press, 4A/4B Superset
        let workout1 = Workout(name: "Foundation - Workout 1", workoutNumber: 1)
        workout1.series = series
        modelContext.insert(workout1)

        addWorkoutExercise(to: workout1, exercise: exercises["Front Squat"]!,
                          label: "1", orderIndex: 1, sets: 5, reps: 5, tempo: "20X0", rest: 120, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Leg Extension"]!,
                          label: "2", orderIndex: 2, sets: 4, reps: 12, tempo: "2010", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Bench Press"]!,
                          label: "3", orderIndex: 3, sets: 4, reps: 12, tempo: "2010", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Incline Dumbbell Flye"]!,
                          label: "4A", orderIndex: 4, sets: 3, reps: 12, tempo: "2010", rest: 30,
                          groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Incline Dumbbell Bench Press"]!,
                          label: "4B", orderIndex: 5, sets: 3, reps: 12, tempo: "2010", rest: 90,
                          groupNumber: 1, modelContext: modelContext)

        // Workout 2: Deadlift, Lat Pulldown, Seated Hamstring Curl, 4A/4B Superset, Cable Rope Pull
        let workout2 = Workout(name: "Foundation - Workout 2", workoutNumber: 2)
        workout2.series = series
        modelContext.insert(workout2)

        addWorkoutExercise(to: workout2, exercise: exercises["Deadlift"]!,
                          label: "1", orderIndex: 1, sets: 5, reps: 5, tempo: "2XX0", rest: 120, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Lat Pulldown"]!,
                          label: "2", orderIndex: 2, sets: 4, reps: 12, tempo: "2011", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Seated Hamstring Curl"]!,
                          label: "3", orderIndex: 3, sets: 4, reps: 12, tempo: "2011", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Chin-up"]!,
                          label: "4A", orderIndex: 4, sets: 3, reps: 8, tempo: "2010", rest: 30,
                          groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Cable Straight-Arm Pulldown"]!,
                          label: "4B", orderIndex: 5, sets: 3, reps: 12, tempo: "2011", rest: 90,
                          groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Cable Rope Pull"]!,
                          label: "5", orderIndex: 6, sets: 3, reps: 12, tempo: "2011", rest: 90, modelContext: modelContext)

        // Workout 3: Overhead Press, Cable Lateral Raise, Cable Straight-Arm Pulldown, Leg Press
        let workout3 = Workout(name: "Foundation - Workout 3", workoutNumber: 3)
        workout3.series = series
        modelContext.insert(workout3)

        addWorkoutExercise(to: workout3, exercise: exercises["Overhead Press"]!,
                          label: "1", orderIndex: 1, sets: 5, reps: 5, tempo: "2010", rest: 120, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Cable Lateral Raise"]!,
                          label: "2", orderIndex: 2, sets: 3, reps: 12, tempo: "2011", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Cable Straight-Arm Pulldown"]!,
                          label: "3", orderIndex: 3, sets: 3, reps: 12, tempo: "2011", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Leg Press"]!,
                          label: "4", orderIndex: 4, sets: 3, reps: 12, tempo: "2010", rest: 90, modelContext: modelContext)
    }

    // MARK: - Month 2: Giant Sets
    static func createMonth2GiantSets(modelContext: ModelContext, exercises: [String: Exercise]) {
        let series = WorkoutSeries(
            seriesNumber: 2,
            title: "Giant Sets",
            seriesType: .giantSets,
            logicType: .giantSet,
            monthNumber: 2,
            defaultRestSeconds: 0,
            supersetRestSeconds: 0,
            circuitRestSeconds: 180,
            strategyDescription: "Four moves back-to-back (A-B-C-D) with 0s rest between, 3min rest after circuit",
            goal: "Torch fat and pack on muscle"
        )
        modelContext.insert(series)

        // Workout 1 - Legs
        let workout1 = Workout(name: "Giant Sets - Legs", workoutNumber: 1)
        workout1.series = series
        modelContext.insert(workout1)

        addWorkoutExercise(to: workout1, exercise: exercises["Dumbbell Squat"]!, label: "1A", orderIndex: 1, sets: 7, reps: 12, tempo: "2000", rest: 0, groupNumber: 1, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Dumbbell Lunge"]!, label: "1B", orderIndex: 2, sets: 7, reps: 16, tempo: "2000", rest: 0, groupNumber: 1, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Dumbbell Side Lunge"]!, label: "1C", orderIndex: 3, sets: 7, reps: 16, tempo: "2000", rest: 0, groupNumber: 1, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Jump Squat"]!, label: "1D", orderIndex: 4, sets: 7, reps: 10, tempo: "X0X0", rest: 180, groupNumber: 1, isCircuit: true, modelContext: modelContext)

        addWorkoutExercise(to: workout1, exercise: exercises["Hanging Leg Raise"]!, label: "2A", orderIndex: 5, sets: 7, reps: 12, tempo: "2701", rest: 0, groupNumber: 2, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Hanging Knee Raise"]!, label: "2B", orderIndex: 6, sets: 7, reps: 12, tempo: "2701", rest: 0, groupNumber: 2, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Gym Ball Pike"]!, label: "2C", orderIndex: 7, sets: 7, reps: 12, tempo: "1111", rest: 0, groupNumber: 2, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Gym Ball Roll-out"]!, label: "2D", orderIndex: 8, sets: 7, reps: 12, tempo: "1111", rest: 180, groupNumber: 2, isCircuit: true, modelContext: modelContext)

        // Workout 2 - Shoulders & Arms
        let workout2 = Workout(name: "Giant Sets - Shoulders & Arms", workoutNumber: 2)
        workout2.series = series
        modelContext.insert(workout2)

        addWorkoutExercise(to: workout2, exercise: exercises["Overhead Press"]!, label: "1A", orderIndex: 1, sets: 7, reps: 12, tempo: "3010", rest: 0, groupNumber: 1, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Push Press"]!, label: "1B", orderIndex: 2, sets: 7, reps: 12, tempo: "2010", rest: 0, groupNumber: 1, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Dumbbell High Pull"]!, label: "1C", orderIndex: 3, sets: 7, reps: 12, tempo: "2000", rest: 0, groupNumber: 1, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Dumbbell Lateral Raise"]!, label: "1D", orderIndex: 4, sets: 7, reps: 12, tempo: "2001", rest: 180, groupNumber: 1, isCircuit: true, modelContext: modelContext)

        addWorkoutExercise(to: workout2, exercise: exercises["Chin-up"]!, label: "2A", orderIndex: 5, sets: 7, reps: 12, tempo: "3000", rest: 0, groupNumber: 2, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Dumbbell Hammer Curl"]!, label: "2B", orderIndex: 6, sets: 7, reps: 12, tempo: "3000", rest: 0, groupNumber: 2, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Triceps Dip"]!, label: "2C", orderIndex: 7, sets: 7, reps: 12, tempo: "3010", rest: 0, groupNumber: 2, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Lying EZ-bar Triceps Extension"]!, label: "2D", orderIndex: 8, sets: 7, reps: 12, tempo: "3010", rest: 180, groupNumber: 2, isCircuit: true, modelContext: modelContext)

        // Workout 3 - Back
        let workout3 = Workout(name: "Giant Sets - Back", workoutNumber: 3)
        workout3.series = series
        modelContext.insert(workout3)

        addWorkoutExercise(to: workout3, exercise: exercises["Pull-up"]!, label: "1A", orderIndex: 1, sets: 7, reps: 12, tempo: "3000", rest: 0, groupNumber: 1, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Dumbbell Bent-over Row"]!, label: "1B", orderIndex: 2, sets: 7, reps: 12, tempo: "3000", rest: 0, groupNumber: 1, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Standing Cable Reverse Flye"]!, label: "1C", orderIndex: 3, sets: 7, reps: 12, tempo: "2001", rest: 0, groupNumber: 1, isCircuit: true, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Cable Face Pull"]!, label: "1D", orderIndex: 4, sets: 7, reps: 12, tempo: "2001", rest: 180, groupNumber: 1, isCircuit: true, modelContext: modelContext)
    }

    // MARK: - Month 3: Finishers
    static func createMonth3Finishers(modelContext: ModelContext, exercises: [String: Exercise]) {
        let series = WorkoutSeries(
            seriesNumber: 3,
            title: "Finishers",
            seriesType: .finishers,
            logicType: .finisher,
            monthNumber: 3,
            defaultRestSeconds: 45,
            supersetRestSeconds: 45,
            circuitRestSeconds: 60,
            strategyDescription: "Supersets (1A/1B) with 45s rest, then Final Move with 60s rest",
            goal: "Push muscles to limit for a leaner look"
        )
        modelContext.insert(series)

        // Workout 1
        let workout1 = Workout(name: "Finishers - Workout 1", workoutNumber: 1)
        workout1.series = series
        modelContext.insert(workout1)

        addWorkoutExercise(to: workout1, exercise: exercises["Squat"]!, label: "1A", orderIndex: 1, sets: 5, reps: 3, tempo: "2010", rest: 45, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Chin-up"]!, label: "1B", orderIndex: 2, sets: 3, reps: 8, tempo: "2010", rest: 45, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Bench Press"]!, label: "2A", orderIndex: 3, sets: 3, reps: 12, tempo: "2010", rest: 45, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Bent-over Row"]!, label: "2B", orderIndex: 4, sets: 3, reps: 12, tempo: "2010", rest: 45, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Dumbbell Overhead Press"]!, label: "3", orderIndex: 5, sets: 3, reps: 15, tempo: "3010", rest: 60, groupNumber: 3, modelContext: modelContext)

        // Workout 2
        let workout2 = Workout(name: "Finishers - Workout 2", workoutNumber: 2)
        workout2.series = series
        modelContext.insert(workout2)

        addWorkoutExercise(to: workout2, exercise: exercises["Front Squat"]!, label: "1A", orderIndex: 1, sets: 3, reps: 12, tempo: "2010", rest: 45, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Triceps Dip"]!, label: "1B", orderIndex: 2, sets: 3, reps: 8, tempo: "2010", rest: 45, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Incline Dumbbell Bench Press"]!, label: "2A", orderIndex: 3, sets: 3, reps: 12, tempo: "2010", rest: 45, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Incline Dumbbell Reverse Flye"]!, label: "2B", orderIndex: 4, sets: 3, reps: 12, tempo: "2010", rest: 45, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Leg Press"]!, label: "3", orderIndex: 5, sets: 3, reps: 25, tempo: "1010", rest: 60, groupNumber: 3, modelContext: modelContext)

        // Workout 3
        let workout3 = Workout(name: "Finishers - Workout 3", workoutNumber: 3)
        workout3.series = series
        modelContext.insert(workout3)

        addWorkoutExercise(to: workout3, exercise: exercises["Deadlift"]!, label: "1A", orderIndex: 1, sets: 4, reps: 10, tempo: "1010", rest: 45, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Push Press"]!, label: "1B", orderIndex: 2, sets: 4, reps: 10, tempo: "2010", rest: 45, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Cable Biceps Curl"]!, label: "2A", orderIndex: 3, sets: 3, reps: 12, tempo: "2010", rest: 45, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Standing Cable Reverse Flye"]!, label: "2B", orderIndex: 4, sets: 3, reps: 12, tempo: "2010", rest: 45, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Hanging Knee Raise"]!, label: "3", orderIndex: 5, sets: 3, reps: 15, tempo: "2010", rest: 60, groupNumber: 3, modelContext: modelContext)
    }

    // MARK: - Month 4: Power
    static func createMonth4Power(modelContext: ModelContext, exercises: [String: Exercise]) {
        let series = WorkoutSeries(
            seriesNumber: 4,
            title: "Power",
            seriesType: .power,
            logicType: .standard,
            monthNumber: 4,
            defaultRestSeconds: 90,
            strategyDescription: "Heavy 5x5 on core lifts with 90s rest",
            goal: "Maximum absolute strength"
        )
        modelContext.insert(series)

        // Workout 1 - Legs
        let workout1 = Workout(name: "Power - Legs", workoutNumber: 1)
        workout1.series = series
        modelContext.insert(workout1)

        addWorkoutExercise(to: workout1, exercise: exercises["Snatch-grip Deadlift"]!, label: "1", orderIndex: 1, sets: 5, reps: 5, tempo: "1010", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Squat"]!, label: "2", orderIndex: 2, sets: 5, reps: 5, tempo: "1010", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Front Squat"]!, label: "3", orderIndex: 3, sets: 5, reps: 5, tempo: "1010", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Leg Press"]!, label: "4", orderIndex: 4, sets: 3, reps: 12, tempo: "1010", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Seated Hamstring Curl"]!, label: "5", orderIndex: 5, sets: 3, reps: 12, tempo: "2010", rest: 90, modelContext: modelContext)

        // Workout 2 - Chest & Back
        let workout2 = Workout(name: "Power - Chest & Back", workoutNumber: 2)
        workout2.series = series
        modelContext.insert(workout2)

        addWorkoutExercise(to: workout2, exercise: exercises["Bench Press"]!, label: "1", orderIndex: 1, sets: 5, reps: 5, tempo: "2010", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Bent-over Row"]!, label: "2", orderIndex: 2, sets: 5, reps: 5, tempo: "2010", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Dumbbell Pull-over"]!, label: "3", orderIndex: 3, sets: 4, reps: 8, tempo: "2010", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Dumbbell Flye"]!, label: "4", orderIndex: 4, sets: 3, reps: 12, tempo: "2010", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Incline Dumbbell Reverse Flye"]!, label: "5", orderIndex: 5, sets: 4, reps: 12, tempo: "2010", rest: 90, modelContext: modelContext)

        // Workout 3 - Shoulders & Arms
        let workout3 = Workout(name: "Power - Shoulders & Arms", workoutNumber: 3)
        workout3.series = series
        modelContext.insert(workout3)

        addWorkoutExercise(to: workout3, exercise: exercises["Chin-up"]!, label: "1", orderIndex: 1, sets: 5, reps: 5, tempo: "2010", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Triceps Dip"]!, label: "2", orderIndex: 2, sets: 5, reps: 5, tempo: "2010", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Push Press"]!, label: "3", orderIndex: 3, sets: 5, reps: 5, tempo: "2010", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["EZ-bar Biceps Curl"]!, label: "4", orderIndex: 4, sets: 3, reps: 12, tempo: "2010", rest: 90, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Lying EZ-bar Triceps Extension"]!, label: "5", orderIndex: 5, sets: 3, reps: 12, tempo: "2010", rest: 90, modelContext: modelContext)
    }

    // MARK: - Month 5: Density
    static func createMonth5Density(modelContext: ModelContext, exercises: [String: Exercise]) {
        let series = WorkoutSeries(
            seriesNumber: 5,
            title: "Density",
            seriesType: .density,
            logicType: .superset,
            monthNumber: 5,
            defaultRestSeconds: 90,
            supersetRestSeconds: 10,
            strategyDescription: "Supersets with 10s sprint rest between moves, 90s rest after pair",
            goal: "Blast fat via elevated heart rate"
        )
        modelContext.insert(series)

        // Workout 1
        let workout1 = Workout(name: "Density - Workout 1", workoutNumber: 1)
        workout1.series = series
        modelContext.insert(workout1)

        addWorkoutExercise(to: workout1, exercise: exercises["Squat"]!, label: "1A", orderIndex: 1, sets: 4, reps: 12, tempo: "3010", rest: 10, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Pull-up"]!, label: "1B", orderIndex: 2, sets: 4, reps: 8, tempo: "2010", rest: 90, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Reverse-grip Bent-over Row"]!, label: "2A", orderIndex: 3, sets: 4, reps: 12, tempo: "2010", rest: 10, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Straight-leg Romanian Deadlift"]!, label: "2B", orderIndex: 4, sets: 4, reps: 12, tempo: "2010", rest: 90, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Dumbbell Bench Press"]!, label: "3A", orderIndex: 5, sets: 4, reps: 12, tempo: "3010", rest: 10, groupNumber: 3, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Dumbbell Lunge"]!, label: "3B", orderIndex: 6, sets: 4, reps: 12, tempo: "2010", rest: 90, groupNumber: 3, modelContext: modelContext)

        // Workout 2
        let workout2 = Workout(name: "Density - Workout 2", workoutNumber: 2)
        workout2.series = series
        modelContext.insert(workout2)

        addWorkoutExercise(to: workout2, exercise: exercises["Deadlift"]!, label: "1A", orderIndex: 1, sets: 4, reps: 12, tempo: "2010", rest: 10, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Triceps Dip"]!, label: "1B", orderIndex: 2, sets: 4, reps: 8, tempo: "3010", rest: 90, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Chin-up"]!, label: "2A", orderIndex: 3, sets: 4, reps: 8, tempo: "3010", rest: 10, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Leg Press"]!, label: "2B", orderIndex: 4, sets: 4, reps: 15, tempo: "2010", rest: 90, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Jump Squat"]!, label: "3A", orderIndex: 5, sets: 4, reps: 15, tempo: "X0X0", rest: 10, groupNumber: 3, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Press-up"]!, label: "3B", orderIndex: 6, sets: 4, reps: 15, tempo: "2010", rest: 90, groupNumber: 3, modelContext: modelContext)

        // Workout 3
        let workout3 = Workout(name: "Density - Workout 3", workoutNumber: 3)
        workout3.series = series
        modelContext.insert(workout3)

        addWorkoutExercise(to: workout3, exercise: exercises["Front Squat"]!, label: "1A", orderIndex: 1, sets: 4, reps: 12, tempo: "2010", rest: 10, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Overhead Press"]!, label: "1B", orderIndex: 2, sets: 4, reps: 10, tempo: "3010", rest: 90, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Hammer-grip Chin-up"]!, label: "2A", orderIndex: 3, sets: 4, reps: 8, tempo: "2010", rest: 10, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Leg Extension"]!, label: "2B", orderIndex: 4, sets: 4, reps: 15, tempo: "2010", rest: 90, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Dumbbell Pull-over"]!, label: "3A", orderIndex: 5, sets: 4, reps: 10, tempo: "2010", rest: 10, groupNumber: 3, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Box Jump"]!, label: "3B", orderIndex: 6, sets: 4, reps: 15, tempo: "X0X0", rest: 90, groupNumber: 3, modelContext: modelContext)
    }

    // MARK: - Month 6: V-Shape
    static func createMonth6VShape(modelContext: ModelContext, exercises: [String: Exercise]) {
        let series = WorkoutSeries(
            seriesNumber: 6,
            title: "V-Shape Hypertrophy",
            seriesType: .vShapeHypertrophy,
            logicType: .superset,
            monthNumber: 6,
            defaultRestSeconds: 60,
            supersetRestSeconds: 60,
            strategyDescription: "Hypertrophy-focused supersets with 60s rest",
            goal: "Achieve V-shaped torso"
        )
        modelContext.insert(series)

        // Workout 1 - Chest & Triceps
        let workout1 = Workout(name: "V-Shape - Chest & Triceps", workoutNumber: 1)
        workout1.series = series
        modelContext.insert(workout1)

        addWorkoutExercise(to: workout1, exercise: exercises["Bench Press"]!, label: "1A", orderIndex: 1, sets: 4, reps: 8, tempo: "3010", rest: 60, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Dumbbell Flye"]!, label: "1B", orderIndex: 2, sets: 4, reps: 12, tempo: "2010", rest: 60, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Triceps Dip"]!, label: "2A", orderIndex: 3, sets: 4, reps: 8, tempo: "3010", rest: 60, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout1, exercise: exercises["Lying EZ-bar Triceps Extension"]!, label: "2B", orderIndex: 4, sets: 4, reps: 12, tempo: "2010", rest: 60, groupNumber: 2, modelContext: modelContext)

        // Workout 2 - Legs
        let workout2 = Workout(name: "V-Shape - Legs", workoutNumber: 2)
        workout2.series = series
        modelContext.insert(workout2)

        addWorkoutExercise(to: workout2, exercise: exercises["Squat"]!, label: "1A", orderIndex: 1, sets: 4, reps: 8, tempo: "3010", rest: 60, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Front Squat"]!, label: "1B", orderIndex: 2, sets: 4, reps: 8, tempo: "3010", rest: 60, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Leg Press"]!, label: "2A", orderIndex: 3, sets: 4, reps: 12, tempo: "1030", rest: 60, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout2, exercise: exercises["Seated Hamstring Curl"]!, label: "2B", orderIndex: 4, sets: 4, reps: 12, tempo: "1030", rest: 60, groupNumber: 2, modelContext: modelContext)

        // Workout 3 - Back & Biceps
        let workout3 = Workout(name: "V-Shape - Back & Biceps", workoutNumber: 3)
        workout3.series = series
        modelContext.insert(workout3)

        addWorkoutExercise(to: workout3, exercise: exercises["Chin-up"]!, label: "1A", orderIndex: 1, sets: 4, reps: 8, tempo: "3010", rest: 60, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Bent-over Row"]!, label: "1B", orderIndex: 2, sets: 4, reps: 8, tempo: "2010", rest: 60, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Standing Cable Reverse Flye"]!, label: "2A", orderIndex: 3, sets: 4, reps: 12, tempo: "2010", rest: 60, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout3, exercise: exercises["Cable Biceps Curl"]!, label: "2B", orderIndex: 4, sets: 4, reps: 12, tempo: "2010", rest: 60, groupNumber: 2, modelContext: modelContext)

        // Workout 4 - Shoulders
        let workout4 = Workout(name: "V-Shape - Shoulders", workoutNumber: 4)
        workout4.series = series
        modelContext.insert(workout4)

        addWorkoutExercise(to: workout4, exercise: exercises["Push Press"]!, label: "1A", orderIndex: 1, sets: 4, reps: 8, tempo: "3010", rest: 60, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout4, exercise: exercises["Seated Dumbbell Arnold Press"]!, label: "1B", orderIndex: 2, sets: 4, reps: 12, tempo: "2010", rest: 60, groupNumber: 1, modelContext: modelContext)
        addWorkoutExercise(to: workout4, exercise: exercises["Dumbbell Upright Row"]!, label: "2A", orderIndex: 3, sets: 4, reps: 10, tempo: "2010", rest: 60, groupNumber: 2, modelContext: modelContext)
        addWorkoutExercise(to: workout4, exercise: exercises["Dumbbell Shrug"]!, label: "2B", orderIndex: 4, sets: 4, reps: 12, tempo: "2110", rest: 60, groupNumber: 2, modelContext: modelContext)
    }

    // MARK: - Helper
    static func addWorkoutExercise(
        to workout: Workout,
        exercise: Exercise,
        label: String,
        orderIndex: Int,
        sets: Int,
        reps: Int,
        tempo: String,
        rest: Int,
        groupNumber: Int? = nil,
        isCircuit: Bool = false,
        modelContext: ModelContext
    ) {
        let workoutExercise = WorkoutExercise(
            orderIndex: orderIndex,
            exerciseLabel: label,
            sets: sets,
            reps: reps,
            tempo: tempo,
            restSeconds: rest,
            groupNumber: groupNumber,
            isCircuit: isCircuit
        )
        workoutExercise.exercise = exercise
        workoutExercise.workout = workout
        modelContext.insert(workoutExercise)
    }
}

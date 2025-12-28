# ApexLift 🏋️

**Advanced Strength Training App with AR Form Coaching**

ApexLift is a professional-grade strength training app designed for iPhone 15 Pro Max, featuring the complete Apex 6-Month Hypertrophy Program with cutting-edge AR form analysis, 3D muscle visualization, and intelligent progressive overload tracking.

![Platform](https://img.shields.io/badge/platform-iOS%2017.0%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![License](https://img.shields.io/badge/license-MIT-green)

## ✨ Features

### 📚 Complete 6-Month Program
- **Month 1:** Foundation Building
- **Month 2:** Strength Phase
- **Month 3:** Neural Adaptation
- **Month 4:** Hypertrophy Focus
- **Month 5:** Strength Peaking
- **Month 6:** V-Shape Specialization

### 🎯 Advanced Visual Coaching

#### AR Form Coach
- Real-time skeleton tracking using Vision framework
- LiDAR-enhanced depth sensing
- Live form feedback cards (Critical/Warning/Success)
- Haptic corrections for form breaks
- Golden path visualization for bar tracking
- **Post-set analysis summary** with rep-by-rep breakdown
- Automatic rep counting

#### 3D Muscle Heatmaps
- Interactive SceneKit mannequin
- Dynamic muscle highlighting based on exercise
- V-Shape amplification for Month 6 (Lats + Side Delts)
- Pinch/rotate/swipe controls

#### Tempo-Synced Silhouettes
- Vector stick figure animations
- 120Hz ProMotion rendering
- Phase-accurate tempo parsing (e.g., "2010")
- Real-time phase indicators (Eccentric/Concentric/Pause)

### 💪 Intelligent Training Features
- **Ghost Data**: See previous performance on every exercise
- **Progressive Overload Tracking**: Automatic weight/rep progression
- **Rest Timer**: Integrated countdown with next exercise preview
- **Workout Logging**: SwiftData-powered set tracking
- **Activity Heatmap**: Visual training frequency calendar

## 🛠 Tech Stack

- **UI Framework:** SwiftUI
- **Data Persistence:** SwiftData (iOS 17+)
- **AR & Computer Vision:** ARKit, Vision framework
- **3D Rendering:** SceneKit, RealityKit
- **Haptics:** Core Haptics
- **Animations:** CADisplayLink (120Hz ProMotion)
- **Architecture:** MVVM

## 📱 Requirements

- iOS 17.0+
- iPhone 15 Pro Max (optimized for 120Hz + LiDAR)
- Xcode 15.0+
- Swift 5.9+

## 🚀 Getting Started

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/yourusername/ApexLift.git
   cd ApexLift
   ```

2. **Open in Xcode:**
   ```bash
   open ApexLiftApp.xcodeproj
   ```

3. **Add Camera Permission:**
   - Select **ApexLiftApp** target → **Info** tab
   - Add key: `NSCameraUsageDescription`
   - Value: `"ApexLift uses the camera for AR form coaching."`

4. **Build and Run:**
   - Select your iPhone 15 Pro Max
   - Press Cmd+R

### First Run

1. App automatically seeds the 6-month program on first launch
2. Navigate to **Training** tab
3. Select **Month 1 - Foundation**
4. Tap **Workout A** to begin
5. Tap **Form Guide** to access visual coaching features

## 📂 Project Structure

```
ApexLiftApp/
├── Models/
│   ├── Exercise.swift           # Exercise data model
│   ├── WorkoutSeries.swift      # Series/month structure
│   └── WorkoutSession.swift     # Workout logging
├── ViewModels/
│   ├── WorkoutEngine.swift      # Workout state machine
│   ├── ARFormCoach.swift        # AR analysis engine
│   ├── TempoParser.swift        # Tempo notation parser
│   ├── TempoAnimationEngine.swift # 120Hz animation driver
│   ├── MuscleMapper.swift       # Exercise → Muscle mapping
│   └── TempoMetronome.swift     # Dynamic Island integration
├── Views/
│   ├── DashboardView.swift      # Main dashboard
│   ├── TrainingView.swift       # Program overview
│   ├── ActiveLiftView.swift     # Workout logging UI
│   ├── InsightsView.swift       # Progress analytics
│   └── FormVisualization/
│       ├── EnhancedFormGuideView.swift   # Tabbed form guide
│       ├── DynamicFormView.swift         # Tempo silhouettes
│       ├── MuscleHeatmapView.swift       # 3D muscle viz
│       ├── ARFormCoachView.swift         # AR camera view
│       ├── FormFeedbackSummaryView.swift # Post-set analysis
│       └── ExerciseSilhouette.swift      # Vector poses
└── Utils/
    ├── DataSeeder.swift         # Program data seeding
    └── Theme.swift              # Electric Amber design system
```

## 🎨 Design System

**Colors:**
- True Black: `#000000`
- Electric Amber: `#FFBF00` (primary accent)
- Dark Gray: `#1C1C1E`
- Medium Gray: `#2C2C2E`

**Typography:**
- System fonts with dynamic sizing
- Monospaced for set counters
- Rounded for tempo displays

## 📖 Key Features Explained

### AR Form Analysis

The AR Form Coach uses:
1. **Vision framework** for skeletal tracking (17 body joints)
2. **Form analysis algorithms** for:
   - Squat depth detection
   - Knee tracking (valgus collapse)
   - Bar path verticality
   - Back angle (deadlifts)
   - Lockout completion (presses)
3. **Haptic feedback** for critical form breaks
4. **History tracking** with timestamped feedback per rep

### Progressive Overload

Built-in strategies per month:
- **Month 1-2:** Linear progression (add 5-10 lbs when reps complete)
- **Month 3:** Neural adaptation (maintain weight, increase reps)
- **Month 4:** Hypertrophy (volume increase, controlled tempo)
- **Month 5:** Strength peaking (low reps, high weight)
- **Month 6:** V-Shape specialization (lat/delt volume amplification)

### Tempo Notation

Format: `[Eccentric][Bottom Pause][Concentric][Top Pause]`

Example: `"2010"`
- 2 seconds lowering (eccentric)
- 0 second pause at bottom
- 1 second lifting (concentric)
- 0 second pause at top

## 📄 Documentation

- [Full Program Details](APEX_LIFT_6_MONTH_PROGRAM.md)
- [Visual Layer Implementation](APEX_VISUAL_LAYER_IMPLEMENTATION.md)
- [Integration Examples](INTEGRATION_EXAMPLE.swift)

## 🤝 Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Apex 6-Month Hypertrophy Program design
- Apple's ARKit and Vision frameworks
- SwiftUI community

## 📧 Contact

For questions or feedback:
- **GitHub Issues:** [Create an issue](https://github.com/yourusername/ApexLift/issues)
- **Email:** your-email@example.com

---

**Built with 💪 for serious lifters**

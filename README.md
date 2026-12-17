
# FitAlgo

**Privacy-focused workout, nutrition, and fitness tracking application for Android and iOS.**

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![License](https://img.shields.io/badge/License-GPL--3.0-green?style=for-the-badge)

## About FitAlgo

FitAlgo is an open-source, offline-first fitness application designed to simplify workout tracking, nutrition management, and personal fitness monitoring.

This project is a customized version of Train Libre, adapted to reflect my personal design preferences, branding, and academic project requirements.

The customization was carried out using AI-assisted development as part of my Diploma in Information Technology academic journey.

## Key Features

- **Workout Tracking:** Record exercises, sets, repetitions, routines, and workout history.
- **Nutrition Tracking:** Monitor calories, macronutrients, hydration, and supplements.
- **Progress Monitoring:** Track bodyweight, body measurements, and fitness trends.
- **AI Meal Capture:** Optional AI-assisted meal logging using a personal API key.
- **Recovery Analytics:** Monitor muscle recovery and workout volume.
- **Offline-First Architecture:** Store fitness data locally on the device.
- **Privacy-Focused:** No mandatory accounts or advertising.
- **Cross-Platform Support:** Designed for Android and iOS.

## Screenshots

<p align="center">
  <img src="assets/screenshots/iOS/en-US/dark/iOS_dark_diary.png" width="23%" alt="Diary">
  <img src="assets/screenshots/iOS/en-US/dark/iOS_dark_running_workout.png" width="23%" alt="Workout">
  <img src="assets/screenshots/iOS/en-US/dark/iOS_dark_nutrition.png" width="23%" alt="Nutrition">
  <img src="assets/screenshots/iOS/en-US/dark/iOS_dark_ai.png" width="23%" alt="AI Meal Capture">
</p>

<p align="center">
  <img src="assets/screenshots/iOS/en-US/dark/iOS_dark_recovery.png" width="23%" alt="Recovery">
  <img src="assets/screenshots/iOS/en-US/dark/iOS_dark_measurements.png" width="23%" alt="Measurements">
  <img src="assets/screenshots/iOS/en-US/dark/iOS_dark_data.png" width="23%" alt="Data Insights">
</p>

*Screenshots from the underlying application, included to illustrate its features.*

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Application programming language |
| SQLite | Local data storage |
| Drift | Database management |
| AI Integration | Optional intelligent meal logging |
| Git & GitHub | Version control and source code hosting |

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android emulator or compatible physical device

### Installation

Clone the repository:

```bash
git clone https://github.com/sheikhmofarhan/FitAlgo.git
```

Navigate to the project directory:

```bash
cd FitAlgo
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

## Documentation

Technical documentation is available in the following files:

- [Developer Overview](documentation/developer/overview.md)
- [Application Architecture](documentation/developer/architecture.md)
- [Data Flow and State Management](documentation/developer/data_flow_and_state.md)
- [Smart Features](documentation/features/overview.md)
- [AI Meal Validation](documentation/features/byok_ai_validation.md)
- [Complete Documentation](documentation/README.md)

## Original Project & Attribution

FitAlgo is based on **Train Libre**, an existing open-source fitness tracking application.

**Original repository:**  
https://github.com/rfivesix/train-libre

I have customized the original application according to my personal preferences, branding, and academic requirements, and republished this modified version on GitHub for educational and portfolio purposes.

The underlying application, architecture, and original features are credited to the original developers and contributors of Train Libre.

FitAlgo is an independent customization and is not an official release of Train Libre.

### Additional Credits

- [Open Food Facts](https://openfoodfacts.org/) — Food database coverage.
- [wger](https://github.com/wger-project/wger) — Exercise database foundation.
- All original open-source contributors.

## License

This project is distributed under the GNU General Public License v3.0 (GPL-3.0).

Original copyright notices and applicable licensing terms remain in effect.

See the [LICENSE](LICENSE) file for full details.

## Maintainer

**Sheikh Farhan**

Diploma in Information Technology  
Government Polytechnic, Palanpur  
Gujarat Technological University

[GitHub Profile](https://github.com/sheikhmofarhan)

---

Customized for learning, academic development, and personal portfolio purposes.

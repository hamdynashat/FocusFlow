<p align="center">
  <img src="assets/images/logo.png" alt="FocusFlow Logo" width="120"/>
</p>

<h1 align="center">FocusFlow</h1>

<p align="center">
  <b>A calm, offline-first intelligent to-do &amp; habit planner</b><br/>
  Built with Flutter · No cloud · No login · 100% private
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.38-blue?logo=flutter" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-3.7-0175C2?logo=dart" alt="Dart"/>
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-green" alt="Platform"/>
  <img src="https://img.shields.io/badge/License-MIT-yellow" alt="License"/>
</p>

---

## ✨ Features

| Feature | Description |
|---------|-------------|
| 📋 **Smart Task Management** | Create, schedule, and track tasks with energy levels, task types, and life areas |
| 📅 **Daily Planner** | Visual timeline planner with date navigation and drag-and-drop scheduling |
| 🎯 **Focus Mode** | Distraction-free Pomodoro-style timer to boost deep work sessions |
| 📊 **Statistics Dashboard** | Track productivity trends with beautiful charts (streaks, completion rates, focus time) |
| 🔔 **Offline Notifications** | Local push notifications for scheduled tasks — no internet required |
| 🌙 **Dark Mode** | Full dark/light theme support with seamless toggling |
| 🌍 **Bilingual (EN/AR)** | Complete English & Arabic localization with RTL layout support |
| 🔒 **100% Offline** | All data stored locally with Hive — your data never leaves your device |

---

## 📱 Screenshots

<!-- Add your screenshots here -->
<!-- ![Home Screen](screenshots/home.png) -->
<!-- ![Focus Mode](screenshots/focus.png) -->
<!-- ![Statistics](screenshots/stats.png) -->

---

## 🏗️ Architecture

FocusFlow follows a **feature-first** architecture with clean separation of concerns:

```
lib/
├── main.dart                    # App entry point
├── core/                        # Shared core modules
│   ├── constants/               # App-wide constants & enums
│   ├── l10n/                    # Localization (EN/AR)
│   ├── theme/                   # Light & dark theme definitions
│   └── utils/                   # Utility functions & extensions
├── features/                    # Feature modules
│   ├── today/                   # Today view & splash screen
│   ├── tasks/                   # Task CRUD screens & providers
│   ├── planner/                 # Daily planner with timeline
│   ├── focus/                   # Focus mode (Pomodoro timer)
│   ├── stats/                   # Statistics & charts
│   ├── habits/                  # Habit tracking
│   └── settings/                # Settings, about, contact
└── shared/                      # Shared services & navigation
    ├── navigation/              # Bottom nav shell
    └── services/                # Database & notification services
```

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| **Framework** | Flutter 3.38 (Dart 3.7) |
| **State Management** | Riverpod |
| **Local Database** | Hive |
| **Notifications** | flutter_local_notifications |
| **Charts** | fl_chart |
| **Localization** | Manual i18n with `AppLocalizations` delegate |
| **Typography** | Inter (Google Fonts) |
| **External Links** | url_launcher |

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (≥ 3.0.0)
- Android Studio / Xcode (for mobile builds)
- A physical device or emulator

### Installation

```bash
# Clone the repository
git clone https://github.com/hamdynashat/FocusFlow.git
cd FocusFlow

# Install dependencies
flutter pub get

# Run on connected device
flutter run
```

### Build APK

```bash
flutter build apk --release
```

The APK will be generated at: `build/app/outputs/flutter-apk/app-release.apk`

### Build for Web

```bash
flutter build web --release
```

---

## 🌍 Localization

FocusFlow supports **English** and **Arabic** with full RTL layout:

- Toggle language in **Settings → Appearance**
- All UI strings, date formats, and number formats are localized
- Localized notification messages

---

## 📂 Key Dependencies

```yaml
dependencies:
  flutter_riverpod: ^2.6.1       # State management
  hive: ^2.2.3                   # Local database
  hive_flutter: ^1.1.0           # Hive Flutter integration
  flutter_local_notifications: ^18.0.1  # Local notifications
  fl_chart: ^0.70.2              # Charts & graphs
  path_provider: ^2.1.5          # File system paths
  intl: ^0.20.2                  # Internationalization
  url_launcher: ^6.3.1           # Open external links
  timezone: ^0.9.2               # Timezone utilities
  flutter_timezone: ^5.0.0       # Device timezone detection
```

---

## 👨‍💻 Developer

**Hamdy Nashat**

- 📧 Email: hamdynashat125@gmail.com
- 📸 [Instagram](https://www.instagram.com/)
- 💬 [Telegram](https://t.me/)
- 💼 [LinkedIn](https://www.linkedin.com/)

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

<p align="center">
  Made with ❤️ and Flutter
</p>

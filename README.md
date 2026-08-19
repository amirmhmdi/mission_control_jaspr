# 🚀 Mission Control (Jaspr Edition)

A modern, responsive **Pomodoro Focus Timer & Mission List** web application built with **[Jaspr](https://jaspr.site)** — the modern Dart web framework.

[![Deploy to GitHub Pages](https://github.com/amirmhmdi/mission_control_jaspr/actions/workflows/deploy.yml/badge.svg)](https://github.com/amirmhmdi/mission_control_jaspr/actions/workflows/deploy.yml)

🌐 **Live Demo**: [https://amirmhmdi.github.io/mission_control_jaspr/](https://amirmhmdi.github.io/mission_control_jaspr/)

---

## 📌 Project Overview & Origin

This project is a complete Dart & Jaspr re-architecture of the original **[Mission Control](https://github.com/amirmhmdi/mission-control)** web application, which was originally implemented in vanilla HTML, CSS, and JavaScript by our team for the **Code Institute AI Augmented FullStack Bootcamp** hackathon.

The entire codebase was converted into a type-safe, component-driven Jaspr application with clean **BLoC state management** and **GetIt dependency injection** by **[amirmhmdi](https://github.com/amirmhmdi)** with the assistance of AI pair programming powered by **Antigravity (Gemini 3.6 Flash!)**.

---

## ✨ Features

- ⏱️ **Pomodoro Focus Timer**:
  - 25-minute Pomodoro focus sessions.
  - 5-minute Short Breaks.
  - 15-minute Long Breaks after completing 4 Pomodoro cycles.
- ⭕ **Dynamic SVG Progress Ring**: Smooth SVG circular track that updates in real-time.
- 🎯 **Mission (Task) List**:
  - Add new missions with validation.
  - Mark a mission as **Current** to focus your session.
  - Check off completed missions (with strikethrough styling).
  - Delete missions on the fly.
- 🧱 **BLoC Architecture**: Clean separation of UI components and business logic (`TimerBloc`, `MissionsBloc`).
- 💉 **Dependency Injection**: Modular service locator using `GetIt` for zero-coupling testing and service abstraction.
- 🧪 **Comprehensive Unit Testing**: Full suite of unit tests for all BLoC events and state transitions using `bloc_test`.
- ⚙️ **Customizable Durations**: Adjustable timer durations for Pomodoro, Short Break, and Long Break.
- 💾 **Local Storage Persistence**: Automatically saves your missions, custom durations, and daily session counts across reloads.
- 🔊 **Web Audio Notifications**: Synthesized completion alert beep using the browser's Web Audio API.
- 🎨 **Modern Dark Aesthetic**: Responsive layout styled with Bootstrap 5.3 and custom dark surface CSS.
- 🚀 **Automated CI/CD**: Automatic unit testing and GitHub Pages deployment powered by GitHub Actions.

---

## 🛠️ Technology Stack

- **Framework**: [Jaspr](https://jaspr.site) (`^0.22.4`) - Client-side rendering mode
- **State Management**: [BLoC](https://pub.dev/packages/bloc) (`^8.1.4`)
- **Dependency Injection**: [GetIt](https://pub.dev/packages/get_it) (`^8.3.0`)
- **Testing**: [bloc_test](https://pub.dev/packages/bloc_test) & [test](https://pub.dev/packages/test)
- **CI/CD & Hosting**: [GitHub Actions](https://github.com/features/actions) & [GitHub Pages](https://pages.github.com/)
- **Language**: [Dart SDK](https://dart.dev) (`^3.9.2`) / Flutter SDK
- **Styling**: Bootstrap 5.3, Google Fonts (Sora & Inter), and custom CSS
- **Browser APIs**: `universal_web` for `localStorage` and `AudioContext`
- **AI Pair Programmer**: Antigravity, powered by Gemini 3.6 Flash!

---

## 📁 Project Structure

```
lib/
├── app.dart                    # Main App Shell & Component Composition
├── injection.dart              # GetIt Service Locator Configuration
├── main.client.dart            # Client Entrypoint for Web Compilation
├── bloc/
│   ├── missions/
│   │   ├── missions_bloc.dart  # Task Management BLoC
│   │   ├── missions_event.dart # Missions Events
│   │   └── missions_state.dart # Missions State & Computed Stats
│   └── timer/
│       ├── timer_bloc.dart     # Focus Timer BLoC & Ticker
│       ├── timer_event.dart    # Timer Events
│       └── timer_state.dart    # Timer State & Calculations
├── components/
│   ├── app_footer.dart         # Footer with Contributor & AI Credits
│   ├── app_header.dart         # Header & Branding Logo
│   ├── instructions_modal.dart # "Mission Briefing" Bootstrap Modal
│   ├── missions_panel.dart     # Missions Form & Task List Component
│   ├── stats_strip.dart        # Mission Statistics Summary
│   └── timer_panel.dart        # Timer Core, SVG Ring, & Settings
├── models/
│   ├── durations.dart          # Timer Durations Data Model
│   └── mission.dart            # Task / Mission Data Model
└── services/
    ├── audio_service.dart      # Abstract Audio Service & Web Audio API
    └── storage_service.dart    # Abstract Storage Service & Web LocalStorage
.github/
└── workflows/
    └── deploy.yml              # GitHub Actions Workflow for Automated Deployment
test/
├── bloc/
│   ├── missions_bloc_test.dart # Unit tests for MissionsBloc
│   └── timer_bloc_test.dart    # Unit tests for TimerBloc
└── mocks/
    └── mock_services.dart      # In-Memory Mock Storage & Audio Services
```

---

## 🚀 CI/CD & GitHub Pages Deployment

This project uses an automated GitHub Actions pipeline ([.github/workflows/deploy.yml](file:///.github/workflows/deploy.yml)).

Every push to `main` or `master`:
1. Sets up the Flutter SDK environment.
2. Resolves dependencies via `flutter pub get`.
3. Runs all 15 BLoC unit tests via `flutter test`.
4. Compiles the production Web bundle via `flutter pub run build_runner build --release -o web:build/jaspr`.
5. Adds a `.nojekyll` configuration and deploys to **GitHub Pages**.

---

## 🏃 Getting Started Locally

### Prerequisites

Ensure you have the [Flutter SDK](https://flutter.dev/docs/get-started/install) installed, along with the Jaspr CLI:

```bash
dart pub global activate jaspr_cli
```

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Run Unit Tests

```bash
flutter test
```

### 3. Run in Development Mode

```bash
jaspr serve
```

Open **`http://localhost:8080`** in your browser. The development server supports Hot Reload upon file changes.

### 4. Build for Production

```bash
flutter pub run build_runner build --release -o web:build/jaspr
```

The compiled production web bundle will be generated inside the `build/jaspr/` directory.

---

## 📜 Credits & Acknowledgments

- **Original Project**: Developed during the Code Institute AI Augmented FullStack Bootcamp hackathon ([amirmhmdi/mission-control](https://github.com/amirmhmdi-mission-control)).
- **Converted to Jaspr by**: [amirmhmdi](https://github.com/amirmhmdi)
- **AI Pair Programmer**: Antigravity, powered by Gemini 3.6 Flash!

# 🚀 Mission Control (Jaspr Edition)

A modern, responsive **Pomodoro Focus Timer & Mission List** web application built with **[Jaspr](https://jaspr.site)** — the modern Dart web framework.

---

## 📌 Project Overview & Origin

This project is a complete Dart & Jaspr re-architecture of the original **[Mission Control](https://github.com/amirmhmdi/mission-control)** web application, which was originally implemented in vanilla HTML, CSS, and JavaScript by our team for the **Code Institute AI Augmented FullStack Bootcamp** hackathon.

The entire codebase was converted into a type-safe, component-driven Jaspr application by **[amirmhmdi](https://github.com/amirmhmdi)** with the assistance of AI pair programming powered by **Antigravity (Gemini 3.6 Flash!)**.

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
- ⚙️ **Customizable Durations**: Adjustable timer durations for Pomodoro, Short Break, and Long Break.
- 💾 **Local Storage Persistence**: Automatically saves your missions, custom durations, and daily session counts across reloads.
- 🔊 **Web Audio Notifications**: Synthesized completion alert beep using the browser's Web Audio API.
- 🎨 **Modern Dark Aesthetic**: Responsive layout styled with Bootstrap 5.3 and custom dark surface CSS.

---

## 🛠️ Technology Stack

- **Framework**: [Jaspr](https://jaspr.site) (`^0.22.4`) - Client-side rendering mode
- **Language**: [Dart SDK](https://dart.dev) (`^3.9.2`)
- **Styling**: Bootstrap 5.3, Google Fonts (Sora & Inter), and custom CSS
- **Browser APIs**: `universal_web` for `localStorage` and `AudioContext`
- **AI Pair Programmer**: Antigravity, powered by Gemini 3.6 Flash!

---

## 📁 Project Structure

```
lib/
├── app.dart                    # Main App Shell & Component Composition
├── main.client.dart            # Client Entrypoint for Web Compilation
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
    ├── audio_service.dart      # Web Audio API Sound Alerts
    └── storage_service.dart    # Web LocalStorage Persistence
```

---

## 🏃 Getting Started

### Prerequisites

Ensure you have the [Dart SDK](https://dart.dev/get-dart) installed, along with the Jaspr CLI:

```bash
dart pub global activate jaspr_cli
```

### 1. Install Dependencies

```bash
dart pub get
```

### 2. Run in Development Mode

```bash
jaspr serve
```

Open **`http://localhost:8080`** in your browser. The development server supports Hot Reload upon file changes.

### 3. Build for Production

```bash
jaspr build
```

The compiled production web bundle will be generated inside the `build/jaspr/` directory.

---

## 📜 Credits & Acknowledgments

- **Original Project**: Developed during the Code Institute AI Augmented FullStack Bootcamp hackathon ([amirmhmdi/mission-control](https://github.com/amirmhmdi-mission-control)).
- **Converted to Jaspr by**: [amirmhmdi](https://github.com/amirmhmdi)
- **AI Pair Programmer**: Antigravity, powered by Gemini 3.6 Flash!

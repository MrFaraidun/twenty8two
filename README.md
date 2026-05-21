# ⏱️ twenty8two (Stamina App)

An ergonomic workspace wellness and activity timer application built with Flutter. The app helps office workers and developers follow the **20-8-2 rule** to reduce sedentary strain:
* **20 minutes** of sitting.
* **8 minutes** of standing.
* **2 minutes** of moving and stretching.

---

## 📱 Features

* **Visual Activity Timer**: Interactive ring animation tracking the current phase (Sitting, Standing, Moving).
* **Movement Guide**: Animated prompts and guides helping users stretch and stay active during the 2-minute movement break.
* **Audio & Haptic Alerts**: Integrated notifications, alert sounds, and device vibration when transitioning between states.
* **Android Background Service**: Keeps tracking time and notifies the user even when the app is minimized or the screen is off.
* **Settings & Preferences**: Customize session duration thresholds, toggle sounds, configure themes (Light/Dark mode), and select languages.

---

## 🛠️ Tech Stack

* **Framework**: Flutter (SDK ^3.11.0)
* **Language**: Dart
* **State Management**: Provider (ProxyProvider for linking settings)
* **Alerts & Service**: 
  * `audioplayers` for alert wav sounds.
  * `vibration` for haptic feedback.
  * `flutter_local_notifications` for foreground notifications.
  * `flutter_background_service` for background worker persistence.
* **Storage**: `shared_preferences` for localized user settings.

---

## 🚀 Getting Started

### Prerequisites
* **Flutter SDK** installed and configured.
* A connected Android/iOS device or emulator.

### Installation & Run
1. Navigate to the project directory:
   ```bash
   cd twenty8two
   ```
2. Get dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```

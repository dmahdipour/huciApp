# HUCI

A Flutter-based mobile application designed for user authentication, profile management, and a social/community experience. The app includes multilingual support, onboarding flows, media and messaging features, personal finance and rewards sections, and a polished dark-themed UI.

## Overview

HUCI is a cross-platform mobile app built with Flutter and Dart. It provides a modern interface for users to sign in, manage personal information, browse content, interact with friends, and access member-related resources across multiple languages.

## Features

- Secure authentication and onboarding flow
- Personal profile editing and avatar management
- Multi-language support, including RTL layouts
- Social features such as friends, stories, and messaging
- Member and income-related dashboards
- Guidance screens and educational content
- Local preferences and music integration
- Responsive Material Design interface

## Tech Stack

- Flutter
- Dart
- Provider for state management
- Dio and HTTP for network communication
- SharedPreferences for local storage
- Image picker and crop tools
- Localization and internationalization support

## Project Structure

```text
.
├── lib/
│   ├── core/
│   ├── features/
│   └── shared/
├── assets/
├── test/
├── README.md
├── RELEASES.md
├── pubspec.yaml
├── analysis_options.yaml
└── devtools_options.yaml
```

## Getting Started

### Prerequisites

- Flutter SDK (compatible with the version declared in `pubspec.yaml`)
- Android Studio or VS Code with Flutter extensions
- An emulator or physical device

### Installation

1. Clone the repository:

```bash
git clone <repository-url>
cd telegram_bot
```

2. Install dependencies:

```bash
flutter pub get
```

3. Run the app:

```bash
flutter run
```

## Common Build Commands

```bash
flutter analyze
flutter test
flutter build apk --release
flutter build ios --release
```

## App Metadata

- Package: `com.chanceflip.huci`
- Version: `1.0.4+1001`
- Platform: Android / iOS / Flutter mobile app

## Release Notes

For recent changes and version history, see [RELEASES.md](./RELEASES.md).

## License

This project is currently set to private and is not published to `pub.dev`.

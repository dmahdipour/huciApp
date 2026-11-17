# HUCI

Private Flutter mobile application for the HUCI platform, covering onboarding, profile management, community features, localized educational content, and premium member experience flows.

## Overview

HUCI is a cross-platform application built with Flutter and Dart. It includes a dark, branded UI, multilingual localization, social interaction tools, media-rich content screens, and a smooth authentication flow designed for a modern mobile experience.

This repository reflects the private GitHub project at https://github.com/dmahdipour/huciApp/tree/v0.133 and is intended for authorized internal use only. It is not published to `pub.dev`.

## Repository

- GitHub: https://github.com/dmahdipour/huciApp/tree/v0.133
- Visibility: Private
- Branch: `v0.133`

## Key Features

- Secure login and onboarding flow
- Profile management and avatar editing
- Multi-language support with RTL-aware layout handling
- Friends, stories, and messaging features
- Home dashboard and member-related widgets
- Income and rewards information screens
- Media, guides, and informational content sections
- Audio and visual enhancements with custom assets and music

## Tech Stack

- Flutter
- Dart
- Provider for state management
- Dio and `http` for API communication
- `shared_preferences` for local persistence
- `image_picker` and `image_cropper` for media operations
- `flutter_localizations` and `intl` for internationalization
- Custom assets, fonts, and multimedia resources

## Project Structure

```text
.
├── .github/
├── .vscode/
├── .dart_tool/
├── .flutter-plugins
├── .flutter-plugins-dependencies
├── .git/
├── .metadata
├── .mimocode/
├── .qodo/
├── android/
├── assets/
│   ├── Apis/
│   │   ├── Friends.txt
│   │   ├── Media/
│   │   ├── MiniGame/
│   │   ├── Notification/
│   │   ├── Play/
│   │   ├── home.txt
│   │   ├── main.txt
│   │   └── ...
│   ├── Pages/
│   │   ├── ChanceFlip/
│   │   ├── Game Guides/
│   │   ├── Media Guides/
│   │   ├── MiniGame Guides/
│   │   ├── Play Guides/
│   │   ├── basicprinciple/
│   │   ├── developer/
│   │   ├── incomes/
│   │   ├── info/
│   │   └── producer/
│   ├── Zodiac/
│   ├── fonts/
│   ├── img/
│   ├── music/
│   ├── android.png
│   ├── ios.png
│   ├── logo.png
│   └── ...
├── ios/
├── lib/
│   ├── core/
│   │   ├── localization/
│   │   ├── models/
│   │   ├── network/
│   │   ├── providers/
│   │   ├── theme/
│   │   ├── utils/
│   │   └── widgets/
│   ├── features/
│   │   ├── auth/
│   │   └── home/
│   ├── shared/
│   │   └── widgets/
│   ├── main.dart
│   └── ...
├── linux/
├── macos/
├── test/
│   └── widget_test.dart
├── web/
├── windows/
├── .gitignore
├── LICENSE
├── README.md
├── RELEASES.md
├── analysis_options.yaml
├── devtools_options.yaml
├── fix.py
├── pubspec.lock
├── pubspec.yaml
├── sample.jpg
├── upload-keystore.jks
└── ...
```

## Prerequisites

Before running the project, make sure the following are installed:

- Flutter SDK compatible with the version declared in `pubspec.yaml`
- Android Studio or VS Code with Flutter support
- Android emulator or physical device
- Xcode for iOS builds on macOS

## Installation

1. Clone the repository:

```bash
git clone https://github.com/dmahdipour/huciApp.git
cd huciApp
```

2. Install dependencies:

```bash
flutter pub get
```

3. Run the app:

```bash
flutter run
```

## Useful Commands

```bash
flutter analyze
flutter test
flutter build apk --release
flutter build ios --release
flutter run --debug
```

## App Metadata

- Package: `com.chanceflip.huci`
- Current version: `1.0.4+1001`
- Platform: Android / iOS / Flutter cross-platform mobile app

## Release History

Recent release notes are available in [RELEASES.md](./RELEASES.md).

## License

This project is protected by the repository's license and is maintained as a private application source.

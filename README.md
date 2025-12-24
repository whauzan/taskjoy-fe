# TaskJoy

A Flutter todo application with a beautiful UI and seamless backend integration.

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (>= 3.2.0)
- [Dart SDK](https://dart.dev/get-dart) (>= 3.2.0)
- iOS: Xcode 14+ (for iOS development)
- Android: Android Studio with Android SDK

## Getting Started

### 1. Clone the repository

```bash
git clone <repository-url>
cd taskjoy_fe
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Run the app

```bash
# Run in debug mode
flutter run

# Run on a specific device
flutter run -d <device_id>

# List available devices
flutter devices
```

## Configuration

### API Base URL

The app connects to the TaskJoy backend API. The default base URL is:

```
https://taskjoy-be.fly.dev
```

To use a custom API URL (e.g., for local development), run with:

```bash
flutter run --dart-define=API_URL=http://localhost:8080
```

## Project Structure

```
lib/
├── core/
│   ├── config/          # Environment configuration
│   ├── constants/       # API endpoints and constants
│   ├── error/           # Exception and failure classes
│   ├── network/         # Dio HTTP client and interceptors
│   ├── router/          # GoRouter navigation
│   ├── storage/         # Secure storage for tokens
│   └── theme/           # App colors, typography, spacing
│
├── features/
│   ├── auth/            # Authentication feature
│   │   ├── data/        # Models, datasources, repository impl
│   │   ├── domain/      # Entities, repository interfaces
│   │   └── presentation/# Screens, widgets, providers
│   │
│   └── todo/            # Todo feature
│       ├── data/        # Models, datasources, repository impl
│       ├── domain/      # Entities, repository interfaces
│       └── presentation/# Screens, widgets, providers
│
├── shared/
│   ├── models/          # Shared data models
│   └── widgets/         # Reusable UI components
│
├── app.dart             # App widget with router
└── main.dart            # Entry point
```

## Features

- User authentication (login, register, logout)
- Secure token storage with auto-refresh
- Dashboard with progress tracking
- Todo CRUD operations
- Optimistic UI updates
- Pull to refresh
- Swipe to delete
- Filter tasks (All, Pending, Completed)

## Tech Stack

- **State Management**: Riverpod
- **Navigation**: GoRouter
- **HTTP Client**: Dio
- **Secure Storage**: flutter_secure_storage
- **Functional Programming**: fpdart (Either type for error handling)

## Building for Production

### Android

```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release
```

### iOS

```bash
# Build for iOS
flutter build ios --release

# Open in Xcode for archive/distribution
open ios/Runner.xcworkspace
```

## Troubleshooting

### CocoaPods issues (iOS)

```bash
cd ios
pod deintegrate
pod install
cd ..
```

### Clean build

```bash
flutter clean
flutter pub get
flutter run
```

### Gradle issues (Android)

```bash
cd android
./gradlew clean
cd ..
flutter run
```

## License

This project is proprietary and confidential.

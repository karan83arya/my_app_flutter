# My App - School Management System

A comprehensive Flutter-based school management system supporting multiple platforms (Android, iOS, Web, Windows, macOS, Linux).

## 📱 Features

- **User Authentication** - Secure login with password recovery
- **Role-Based Access** - Different dashboards for Students, Teachers, and Admins
- **Admission Management** - Track enquiries and conversion to admissions
- **Library System** - Book management, requests, and penalties
- **Fee Management** - Fee collection, discounts, and payment history
- **Student Management** - Student lists, birthdays, and admit cards
- **Class Management** - Timetables and teacher assignments
- **Support Tickets** - Ticket creation and tracking
- **User Management** - Administrative user control
- **Multi-Platform** - Works on Android, iOS, Web, Windows, macOS, and Linux

## 🚀 Quick Start

### Prerequisites
- Flutter SDK (Latest stable)
- Dart SDK
- Android Studio/Xcode (for mobile development)

### Installation

```bash
# 1. Clone the repository
git clone <repository-url>
cd my_app

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run
```

### Supported Devices
```bash
# Android
flutter run -d android

# iOS
flutter run -d ios

# Web
flutter run -d chrome

# Windows/macOS/Linux
flutter run -d windows
```

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point
└── src/
    ├── core/               # Core services (API, Storage)
    ├── features/           # Feature modules (Auth, Dashboard, etc.)
    ├── widgets/            # Reusable UI components
    ├── routes/             # Navigation routes
    └── theme/              # App theming
```

## 🏗️ Architecture

**Feature-Based MVVM Architecture:**
- Each feature is self-contained and independent
- Shared services in `core/` for API and storage
- Reusable widgets in `widgets/`
- Centralized routing in `routes/app_routes.dart`

## 📚 Documentation

For **complete documentation**, see [PROJECT_DOCUMENTATION.md](PROJECT_DOCUMENTATION.md)

This includes:
- Detailed feature descriptions
- Architecture patterns
- Development workflow
- API integration guide
- Troubleshooting tips
- Deployment instructions

## 🔑 Key Files

| File | Purpose |
|------|---------|
| `lib/main.dart` | App initialization |
| `lib/src/core/api/api_service.dart` | Backend API calls |
| `lib/src/core/storage/secure_storage.dart` | Secure data storage |
| `lib/src/routes/app_routes.dart` | All navigation routes |
| `pubspec.yaml` | Dependencies |

## 🛠️ Development

### Adding a New Feature

1. Create folder in `lib/src/features/feature_name/`
2. Create screens and components
3. Add routes to `lib/src/routes/app_routes.dart`
4. Add API endpoints if needed in `core/api/api_service.dart`

### Adding a Shared Widget

1. Create file in `lib/src/widgets/`
2. Build reusable component
3. Import and use across features

### Code Quality

```bash
# Analyze code
flutter analyze

# Format code
dart format lib/

# Run tests
flutter test
```

## 🔐 Environment Setup

Update these configurations:
- **API Endpoint** - `lib/src/core/api/api_service.dart`
- **App Theme** - `lib/src/theme/app_theme.dart`
- **Secure Storage** - `lib/src/core/storage/secure_storage.dart`

## 🚢 Building for Release

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS App
flutter build ios --release

# Web
flutter build web --release
```

## 🐛 Troubleshooting

**Build Issues:**
```bash
flutter clean
flutter pub get
flutter run
```

**Package Not Found:**
```bash
flutter pub upgrade
```

**State Not Updating:**
- Check state management implementation
- Verify widgets are rebuilding correctly

See [PROJECT_DOCUMENTATION.md](PROJECT_DOCUMENTATION.md) for more troubleshooting.

## 📖 Learning Resources

- [Flutter Documentation](https://flutter.dev)
- [Dart Language Guide](https://dart.dev)
- [Flutter Best Practices](https://flutter.dev/docs/testing/best-practices)

## 🤝 Contributing

When adding new features:
1. Follow the existing project structure
2. Place files in appropriate feature/widget folders
3. Add routes to `app_routes.dart`
4. Update documentation when adding major features
5. Test across multiple platforms

## 📝 Project Guidelines

- **Naming Convention:** snake_case for files, camelCase for classes
- **Architecture:** Feature-based with separated concerns
- **Reusability:** Extract common widgets to `widgets/` folder
- **API Calls:** Centralize in `core/api/api_service.dart`
- **Documentation:** Comment complex logic and business rules

## 📞 Support

For project-specific issues:
1. Check [PROJECT_DOCUMENTATION.md](PROJECT_DOCUMENTATION.md)
2. Review relevant feature code
3. Check Flutter documentation

## 📄 License

[Add your license information]

## 👤 Author

**Project Created By:** [Your Name]  
**Last Updated:** 2026-07-04  
**Version:** 1.0.0

---

**For detailed documentation, setup instructions, and troubleshooting, please refer to [PROJECT_DOCUMENTATION.md](PROJECT_DOCUMENTATION.md)**

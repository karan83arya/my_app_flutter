# Getting Started - For New Developers

Welcome to the My App development team! This guide will help you get up and running quickly.

## 📋 Day 1 Checklist

- [ ] Read the [README.md](README.md) (5 min)
- [ ] Setup your development environment (30 min)
- [ ] Run the app locally (10 min)
- [ ] Explore the project structure (15 min)
- [ ] Read the [PROJECT_DOCUMENTATION.md](PROJECT_DOCUMENTATION.md) (1-2 hours)

## 🎯 Step-by-Step Setup

### 1. Install Flutter & Dart

**Windows:**
```powershell
# Using Chocolatey
choco install flutter

# Or download from https://flutter.dev/docs/get-started/install/windows
```

**macOS:**
```bash
brew install flutter
```

**Linux:**
```bash
# See https://flutter.dev/docs/get-started/install/linux
```

Verify installation:
```bash
flutter --version
dart --version
```

### 2. Clone the Project

```bash
git clone <repository-url>
cd my_app
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the App

```bash
# List available devices
flutter devices

# Run on your device/emulator
flutter run
```

## 🗺️ Understanding the Project

### File Structure Overview

```
my_app/
├── lib/src/
│   ├── core/          ← Shared services (API, Storage)
│   ├── features/      ← Feature modules (each feature has screens)
│   ├── widgets/       ← Reusable UI components
│   ├── routes/        ← Navigation constants
│   └── theme/         ← App colors & fonts
├── README.md          ← Quick overview (START HERE)
└── PROJECT_DOCUMENTATION.md  ← Detailed docs
```

### Key Concepts

**1. Features:** Each module (admission, library, fees, etc.) is in `features/`
```
admission/
├── adm_dashboard.dart
├── admission_enquiries.dart
└── admission_conversionreport.dart
```

**2. Core Services:** Shared functionality in `core/`
- `api_service.dart` - All API calls
- `secure_storage.dart` - Store credentials securely

**3. Widgets:** Reusable UI components in `widgets/`
- Used across multiple screens
- Reduces code duplication

**4. Routes:** Navigation constants in `routes/app_routes.dart`
- Reference routes instead of hardcoding

## 💻 Common Development Tasks

### Task 1: View a Feature

Let's explore the Admission feature:

```bash
# Open VS Code
code .

# Navigate to: lib/src/features/admission/
# You'll see all admission-related screens
```

### Task 2: Add a New Screen

1. Create file in the feature folder:
   ```dart
   // lib/src/features/admission/new_screen.dart
   class NewScreen extends StatelessWidget {
     @override
     Widget build(BuildContext context) {
       return Scaffold(
         appBar: AppBar(title: Text('New Screen')),
         body: Center(child: Text('Content')),
       );
     }
   }
   ```

2. Add route in `lib/src/routes/app_routes.dart`:
   ```dart
   static const String newScreen = '/admission/new-screen';
   ```

3. Navigate to it:
   ```dart
   Navigator.push(
     context,
     MaterialPageRoute(builder: (_) => NewScreen())
   );
   ```

### Task 3: Make an API Call

1. Add method in `lib/src/core/api/api_service.dart`:
   ```dart
   Future<List<Student>> fetchStudents() async {
     try {
       final response = await http.get(Uri.parse('$baseUrl/students'));
       if (response.statusCode == 200) {
         // Parse and return data
       }
     } catch (e) {
       // Handle error
     }
   }
   ```

2. Use in your screen:
   ```dart
   final apiService = ApiService();
   final students = await apiService.fetchStudents();
   ```

### Task 4: Use a Shared Widget

```dart
import 'package:my_app/src/widgets/modern_input.dart';

// Use in your screen
ModernInput(
  label: 'Email',
  onChanged: (value) { /* handle */ },
)
```

## 🧪 Testing Your Changes

```bash
# Test on Android emulator
flutter run -d emulator-5554

# Test on iOS simulator
flutter run -d ios

# Test on web
flutter run -d chrome

# Test on multiple platforms
flutter run -d all
```

## 🔍 Debugging

### View Logs
```bash
flutter logs
```

### Hot Reload (See changes instantly)
```bash
# Press 'r' in terminal while running, or
flutter run -d <device> --hot
```

### Debug Mode
```bash
flutter run --debug
```

### Profile Mode (Performance testing)
```bash
flutter run --profile
```

## 📚 Important Resources

- [Project Documentation](PROJECT_DOCUMENTATION.md) - Complete guide
- [Flutter Docs](https://flutter.dev) - Official Flutter documentation
- [Dart Docs](https://dart.dev) - Official Dart documentation

## 🤔 Frequently Asked Questions

**Q: Where do I add a new feature?**  
A: Create a new folder in `lib/src/features/` and follow the existing pattern.

**Q: How do I navigate between screens?**  
A: Use `Navigator.push()` or reference `AppRoutes` constants. See PROJECT_DOCUMENTATION.md for details.

**Q: Where are API calls made?**  
A: In `lib/src/core/api/api_service.dart` - centralized location.

**Q: How do I store user data securely?**  
A: Use `lib/src/core/storage/secure_storage.dart`.

**Q: Which widgets should I reuse?**  
A: Check `lib/src/widgets/` first. If available, import and use it.

**Q: How do I run tests?**  
A: Run `flutter test` in terminal.

## 🆘 Troubleshooting

### "Package not found" Error
```bash
flutter pub get
flutter pub upgrade
```

### App Won't Build
```bash
flutter clean
flutter pub get
flutter run
```

### Hot Reload Not Working
```bash
# Restart the app
flutter run
```

### Can't Connect to Device
```bash
flutter devices  # List devices
adb kill-server  # (Android) Restart ADB
```

## 📞 Getting Help

1. **Documentation** → Check [PROJECT_DOCUMENTATION.md](PROJECT_DOCUMENTATION.md)
2. **Code** → Look at similar existing features
3. **Online** → Search Flutter/Dart docs at [flutter.dev](https://flutter.dev)
4. **Team** → Ask senior developers on the team

## ✅ Validation Checklist

Before committing your first change:

- [ ] Code follows existing patterns
- [ ] App runs without errors
- [ ] Hot reload works
- [ ] Tested on target device/platform
- [ ] No unnecessary imports
- [ ] Code is commented where complex
- [ ] Feature is in correct `features/` folder
- [ ] Routes added to `app_routes.dart` if applicable

## 🎓 Next Steps

1. **Explore existing code** - Look at 2-3 complete features
2. **Pick a small task** - Make your first contribution
3. **Read PROJECT_DOCUMENTATION.md** - Full understanding
4. **Join team meetings** - Understand architecture decisions

## 📖 Quick Command Reference

```bash
# Setup
flutter pub get              # Install dependencies
flutter clean               # Clean build files

# Development
flutter run                 # Run app
flutter run -d chrome      # Run on web
flutter logs               # View logs
flutter analyze            # Check for issues

# Testing
flutter test               # Run tests
flutter test --coverage   # Coverage report

# Building
flutter build apk          # Build Android
flutter build ios          # Build iOS
flutter build web          # Build web

# Formatting
dart format lib/           # Format code
flutter analyze            # Lint code
```

---

**Ready to start coding? Great! Pick a small task and make your first contribution! 🚀**

For detailed information, always refer to [PROJECT_DOCUMENTATION.md](PROJECT_DOCUMENTATION.md).


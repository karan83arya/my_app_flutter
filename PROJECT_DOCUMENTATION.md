# My App - Complete Project Documentation

## Table of Contents
1. [Project Overview](#project-overview)
2. [Project Structure](#project-structure)
3. [Features](#features)
4. [Setup & Installation](#setup--installation)
5. [Architecture](#architecture)
6. [Core Services](#core-services)
7. [Routing](#routing)
8. [Development Workflow](#development-workflow)
9. [Testing](#testing)
10. [Deployment](#deployment)
11. [Troubleshooting](#troubleshooting)

---

## Project Overview

**Project Name:** My App  
**Type:** Flutter Multi-platform Application (Mobile & Web)  
**Target Platforms:** Android, iOS, Web, Windows, macOS, Linux  
**Purpose:** School Management System with multiple roles and features

### Key Features
- User authentication (login, password reset)
- Role-based dashboards (Student, Teacher, Admin)
- Admission management with enquiry tracking
- Library management system
- Fee collection and management
- Class & timetable management
- Student management (list, birthday tracking, admit cards)
- Teacher management
- Ticket/support system
- User management

### Tech Stack
- **Framework:** Flutter (Dart)
- **State Management:** [Add your state management library - Provider/Riverpod/BLoC]
- **Backend API:** [Add your backend URL/framework]
- **Storage:** Secure storage for credentials & local data
- **Plugins:** 
  - `flutter_inappwebview` - Web content
  - `image_picker_android` - Image selection
  - `sqflite_android` - Local database
  - `shared_preferences_android` - App preferences
  - `connectivity_plus` - Network status
  - `device_info_plus` - Device info
  - `syncfusion_flutter_pdfviewer` - PDF viewing
  - `url_launcher_android` - URL handling

---

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── src/
│   ├── core/                          # Core functionality
│   │   ├── api/
│   │   │   └── api_service.dart      # API calls & HTTP client
│   │   └── storage/
│   │       └── secure_storage.dart   # Secure credential storage
│   │
│   ├── features/                      # Feature modules (feature-based architecture)
│   │   ├── auth/                      # Authentication
│   │   │   ├── login_screen.dart
│   │   │   └── login_forget_password.dart
│   │   │
│   │   ├── dashboard/                 # Dashboard (multiple role variants)
│   │   │   ├── dashboard_page.dart
│   │   │   ├── dashboard_default.dart
│   │   │   ├── dashboard_student.dart
│   │   │   ├── dashboard_teacher.dart
│   │   │   └── dashboard_supadmin.dart
│   │   │
│   │   ├── admission/                 # Admission enquiry management
│   │   │   ├── admission_enquiries.dart
│   │   │   ├── admission_raise_enquiry.dart
│   │   │   ├── admission_conversionreport.dart
│   │   │   ├── adm_dashboard.dart
│   │   │   └── adm_enq_detail.dart
│   │   │
│   │   ├── library/                   # Library management
│   │   │   ├── lib_admin_dashboard.dart
│   │   │   ├── lib_bookmanagement.dart
│   │   │   ├── lib_book_request.dart
│   │   │   ├── lib_manage_book_request.dart
│   │   │   ├── lib_book_penalty.dart
│   │   │   ├── lib_return_book.dart
│   │   │   ├── lib_add_book.dart
│   │   │   ├── lib_book_details.dart
│   │   │   └── lib_student_dashboard.dart
│   │   │
│   │   ├── fees/                      # Fee management
│   │   │   ├── fee_assignment.dart
│   │   │   ├── fee_collect.dart
│   │   │   ├── fee_discount.dart
│   │   │   ├── fee_history_page.dart
│   │   │   ├── fee_management_page.dart
│   │   │   ├── fee_structure.dart
│   │   │   └── fee_structure_form.dart
│   │   │
│   │   ├── students/                  # Student management
│   │   │   ├── student_list.dart
│   │   │   ├── student_birthday.dart
│   │   │   └── student_admitcard.dart
│   │   │
│   │   ├── classes/                   # Class management
│   │   │   ├── class_list.dart
│   │   │   ├── class_teachers.dart
│   │   │   ├── class_teacher_add.dart
│   │   │   └── class_timetable.dart
│   │   │
│   │   ├── teachers/                  # Teacher management
│   │   │   └── teachers_list.dart
│   │   │
│   │   ├── tickets/                   # Support ticket system
│   │   │   ├── tickets.dart
│   │   │   ├── ticket_form.dart
│   │   │   └── user_tickets.dart
│   │   │
│   │   ├── users/                     # User management
│   │   │   ├── user_management.dart
│   │   │   ├── add_user.dart
│   │   │   └── edit_user.dart
│   │   │
│   │   ├── school/                    # School settings/list
│   │   │   └── school_list.dart
│   │   │
│   │   ├── profile/                   # User profile
│   │   │   └── profile_page.dart
│   │   │
│   │   └── web/                       # Web-specific features
│   │
│   ├── widgets/                       # Shared UI components
│   │   ├── app_layout.dart           # Main app layout wrapper
│   │   ├── avatar_utils.dart         # Avatar component
│   │   ├── book_request_popup.dart
│   │   ├── class_icon_utils.dart
│   │   ├── common_details_popup.dart
│   │   ├── custom_floating_button.dart
│   │   ├── form_widget.dart          # Reusable form fields
│   │   ├── location_selector.dart
│   │   ├── manage_book_request_popup.dart
│   │   ├── modern_input.dart         # Modern input field
│   │   ├── penalty_details_popup.dart
│   │   ├── support_header.dart
│   │   └── text_utils.dart           # Text styling utilities
│   │
│   ├── routes/                        # Navigation & routing
│   │   └── app_routes.dart           # All route constants
│   │
│   └── theme/                         # App theming (to be created)
│       └── app_theme.dart            # Colors, fonts, themes
│
├── assets/
│   ├── images/                        # App images
│   └── icons/                         # App icons (CSVs with icon data)
│
├── pubspec.yaml                       # Dependencies & configuration
├── analysis_options.yaml              # Dart analysis rules
└── README.md

android/                              # Android native code
ios/                                  # iOS native code
web/                                  # Web build
windows/                              # Windows build
macos/                                # macOS build
linux/                                # Linux build
```

### Why This Structure?

**Feature-Based Architecture:**
- Each feature is self-contained in its own folder
- Easy to find related screens and logic
- Scales well as app grows
- New developers can understand features independently

**Core Separation:**
- `core/` contains shared services (API, storage)
- Used across multiple features
- Single source of truth for API calls and data persistence

**Widgets Separation:**
- `widgets/` contains reusable UI components
- Shared across features
- Reduces code duplication

---

## Features

### 1. Authentication (`features/auth/`)
- **Login Screen** - User login with credentials
- **Forget Password** - Password reset functionality
- **Session Management** - Handled via `core/storage/secure_storage.dart`

### 2. Dashboard (`features/dashboard/`)
- **Default Dashboard** - General overview
- **Student Dashboard** - Student-specific view
- **Teacher Dashboard** - Teacher-specific view
- **Admin/SuperAdmin Dashboard** - Administrative view
- **Role-Based Rendering** - Different layouts based on user role

### 3. Admission (`features/admission/`)
- **Admission Dashboard** - Overview of admissions
- **Raise Enquiry** - Create new admission enquiries
- **Enquiries List** - View all enquiries
- **Enquiry Details** - View specific enquiry details
- **Conversion Report** - Track enquiry to admission conversion
- **Status Tracking** - Follow enquiry progress

### 4. Library (`features/library/`)
- **Admin Dashboard** - Library admin view
- **Book Management** - Add, edit, delete books
- **Book Requests** - Students request books
- **Manage Requests** - Admin approves/denies requests
- **Book Penalties** - Track overdue penalties
- **Return Books** - Track book returns
- **Book Details** - View book information
- **Student Dashboard** - Student library view

### 5. Fees (`features/fees/`)
- **Fee Structure** - Define fee types and amounts
- **Fee Assignment** - Assign fees to students/classes
- **Fee Collection** - Record fee payments
- **Fee Discounts** - Apply discounts to fees
- **Fee History** - View payment history
- **Fee Management** - Overall fee administration

### 6. Students (`features/students/`)
- **Student List** - View all students
- **Birthday Tracking** - Upcoming birthdays
- **Admit Card** - Generate/view admit cards

### 7. Classes (`features/classes/`)
- **Class List** - View all classes
- **Class Teachers** - Assign/manage teachers
- **Timetable** - View/manage class schedule

### 8. Teachers (`features/teachers/`)
- **Teachers List** - View all teachers

### 9. Tickets (`features/tickets/`)
- **Support Tickets** - Admin view of all tickets
- **Ticket Form** - Create new support ticket
- **User Tickets** - User's own tickets

### 10. User Management (`features/users/`)
- **User List** - View all users
- **Add User** - Create new user
- **Edit User** - Modify user details

### 11. Other Features
- **School List** - School management
- **Profile** - User profile management
- **Web Features** - Web-specific functionality

---

## Setup & Installation

### Prerequisites
- Flutter SDK (Latest stable version)
- Dart SDK (comes with Flutter)
- Android Studio or Xcode (for mobile development)
- Git

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd my_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate build files** (if using Riverpod/code generation)
   ```bash
   flutter pub run build_runner build
   ```

4. **Configure environment**
   - Update API endpoint in `lib/src/core/api/api_service.dart`
   - Configure secure storage credentials
   - Set up device-specific configurations

5. **Run the app**
   ```bash
   # Android
   flutter run -d android

   # iOS
   flutter run -d ios

   # Web
   flutter run -d chrome

   # Windows
   flutter run -d windows

   # macOS
   flutter run -d macos

   # Linux
   flutter run -d linux
   ```

### Configuration Files

**`pubspec.yaml`** - Dependencies and project metadata  
**`analysis_options.yaml`** - Dart analysis rules  
**`android/build.gradle.kts`** - Android build configuration  
**`ios/Runner.xcodeproj`** - iOS project configuration  

---

## Architecture

### Design Pattern: Feature-Based MVVM/MVC

```
Feature
├── UI Layer (Screens/Pages)
│   ├── User interaction
│   ├── Display data
│   └── Call services
├── Business Logic Layer
│   ├── State management
│   ├── Data processing
│   └── Validation
└── Data Layer
    ├── API calls (core/api/)
    ├── Local storage (core/storage/)
    └── Models
```

### Data Flow

1. **User Action** - User interacts with UI
2. **Event Triggered** - Screen calls service/API
3. **Data Fetched** - API service retrieves data
4. **State Updated** - UI updates with new data
5. **Screen Re-renders** - User sees changes

### Core Services

#### 1. API Service (`core/api/api_service.dart`)
```dart
// Handles all HTTP requests to backend
- GET requests (fetch data)
- POST requests (create/update)
- PUT requests (updates)
- DELETE requests (deletions)
- Error handling
- Token management
```

#### 2. Secure Storage (`core/storage/secure_storage.dart`)
```dart
// Securely stores sensitive data
- User authentication tokens
- Login credentials
- User preferences
- Encrypted data storage
```

---

## Routing

### Available Routes

All routes are defined in `lib/src/routes/app_routes.dart`:

```dart
// Auth Routes
AppRoutes.login
AppRoutes.loginForgetPassword

// Dashboard Routes
AppRoutes.dashboard
AppRoutes.dashboardStudent
AppRoutes.dashboardTeacher
AppRoutes.dashboardSupadmin

// Feature Routes
AppRoutes.admissionDashboard
AppRoutes.libraryAdminDashboard
AppRoutes.feeManagementPage
// ... and many more
```

### How to Navigate

**Current Method (Direct Class Call):**
```dart
Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => AdmissionDashboard())
);
```

**Future Method (Named Routes):**
```dart
Navigator.pushNamed(context, AppRoutes.admissionDashboard);
```

Both methods work and can be mixed in the codebase.

---

## Development Workflow

### Adding a New Feature

1. **Create feature folder** in `lib/src/features/`
   ```
   lib/src/features/new_feature/
   ```

2. **Create screens/pages** in the feature folder
   ```dart
   // new_feature_screen.dart
   class NewFeatureScreen extends StatelessWidget {
     @override
     Widget build(BuildContext context) {
       return Scaffold(
         appBar: AppBar(title: Text('New Feature')),
         body: Center(child: Text('Feature content')),
       );
     }
   }
   ```

3. **Add route** to `lib/src/routes/app_routes.dart`
   ```dart
   static const String newFeature = '/new-feature';
   ```

4. **Create reusable widgets** if needed in `lib/src/widgets/`

5. **Add API calls** to `lib/src/core/api/api_service.dart` if needed

6. **Test the feature** across all platforms

### Adding a New Widget

1. **Create widget file** in `lib/src/widgets/`
   ```dart
   // my_custom_widget.dart
   class MyCustomWidget extends StatelessWidget {
     final String title;
     final Function() onTap;
     
     const MyCustomWidget({
       required this.title,
       required this.onTap,
     });

     @override
     Widget build(BuildContext context) {
       return // Widget implementation
     }
   }
   ```

2. **Use in features**
   ```dart
   import 'package:my_app/src/widgets/my_custom_widget.dart';
   
   MyCustomWidget(
     title: 'Click me',
     onTap: () { /* action */ },
   )
   ```

### API Integration

1. **Add endpoint** to `api_service.dart`
   ```dart
   Future<List<Student>> fetchStudents() async {
     try {
       final response = await http.get(Uri.parse('$baseUrl/students'));
       if (response.statusCode == 200) {
         return parseStudents(response.body);
       } else {
         throw Exception('Failed to load students');
       }
     } catch (e) {
       // Handle error
     }
   }
   ```

2. **Call from screen**
   ```dart
   final students = await apiService.fetchStudents();
   ```

3. **Handle errors and loading states**

---

## Testing

### Unit Tests
```bash
flutter test test/
```

### Widget Tests
```bash
flutter test test/widget_test.dart
```

### Integration Tests
```bash
flutter test integration_test/
```

### Common Test Commands
```bash
# Run all tests
flutter test

# Run specific test
flutter test test/widget_test.dart

# Run with coverage
flutter test --coverage
```

---

## Deployment

### Android
```bash
# Build APK
flutter build apk --release

# Build App Bundle (for Google Play)
flutter build appbundle --release
```

### iOS
```bash
# Build iOS app
flutter build ios --release
```

### Web
```bash
# Build web app
flutter build web --release
```

### Windows/macOS/Linux
```bash
# Build for respective platform
flutter build windows --release
flutter build macos --release
flutter build linux --release
```

---

## Important Files Reference

| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry point, initializations |
| `lib/src/core/api/api_service.dart` | All API calls |
| `lib/src/core/storage/secure_storage.dart` | Secure data storage |
| `lib/src/routes/app_routes.dart` | All route constants |
| `lib/src/theme/app_theme.dart` | App colors, fonts, themes |
| `pubspec.yaml` | Dependencies & metadata |
| `analysis_options.yaml` | Dart linting rules |

---

## Troubleshooting

### Common Issues

**Issue: "Package not found" error**
```bash
# Solution
flutter pub get
flutter pub upgrade
```

**Issue: Build failures**
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

**Issue: Secure storage not working**
- Check Android/iOS permissions in manifest files
- Verify keystore configuration

**Issue: API calls failing**
- Check backend endpoint in `api_service.dart`
- Verify network connectivity
- Check request/response format

**Issue: State not updating**
- Verify state management setup
- Check if widgets are listening to state changes
- Ensure proper setState() or provider updates

### Useful Flutter Commands

```bash
# Get device information
flutter devices

# Analyze code
flutter analyze

# Format code
dart format lib/

# Run with profiling
flutter run --profile

# Run with verbose output
flutter run -v

# Clean project
flutter clean
```

---

## Contact & Support

For questions or issues regarding the project:
1. Check this documentation first
2. Review existing code comments
3. Check Flutter documentation: https://flutter.dev
4. Contact development team

---

**Last Updated:** [Add date]  
**Version:** 1.0.0  
**Maintained By:** [Previous Developer Name]


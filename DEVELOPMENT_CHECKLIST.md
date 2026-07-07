# Development Checklist - My App

Quick checklists for common development tasks. Print or bookmark this for quick reference!

## ✅ Setting Up Your Development Environment

- [ ] Install Flutter SDK (latest stable)
- [ ] Install Android Studio / Xcode
- [ ] Install VS Code and Flutter extension
- [ ] Clone the repository
- [ ] Run `flutter pub get` to install dependencies
- [ ] Run `flutter doctor` to verify setup
- [ ] Connect device or start emulator
- [ ] Run `flutter run` and verify app launches
- [ ] Review [GETTING_STARTED.md](GETTING_STARTED.md)
- [ ] Review [PROJECT_DOCUMENTATION.md](PROJECT_DOCUMENTATION.md)

## ✅ Creating a New Feature

When adding a completely new feature module:

**Folder Structure:**
- [ ] Create `lib/src/features/feature_name/` directory
- [ ] Create main screen file: `feature_name_screen.dart`
- [ ] Create sub-screen files if needed

**Code Implementation:**
- [ ] Implement feature screens with proper widget structure
- [ ] Add error handling and loading states
- [ ] Add input validation if needed
- [ ] Use existing shared widgets from `lib/src/widgets/`

**Navigation:**
- [ ] Add route constant to `lib/src/routes/app_routes.dart`
- [ ] Test navigation to the new screen
- [ ] Update app navigation menu if applicable

**API Integration:**
- [ ] Add API endpoints to `lib/src/core/api/api_service.dart`
- [ ] Handle success and error responses
- [ ] Test API calls with mock data first

**Testing:**
- [ ] Test on Android emulator
- [ ] Test on iOS simulator (if available)
- [ ] Test on Web
- [ ] Test error scenarios
- [ ] Test loading states
- [ ] Test navigation

**Documentation:**
- [ ] Add feature description to [PROJECT_DOCUMENTATION.md](PROJECT_DOCUMENTATION.md)
- [ ] Add code comments for complex logic
- [ ] Document API endpoints used

## ✅ Adding a New Screen to Existing Feature

Quick process for adding a screen to an existing feature:

**File Creation:**
- [ ] Create `.dart` file in feature folder
- [ ] Name following pattern: `feature_descriptive_name.dart`

**Implementation:**
- [ ] Create `StatelessWidget` or `StatefulWidget` class
- [ ] Add `Scaffold` with `AppBar`
- [ ] Implement main body content
- [ ] Add error handling
- [ ] Use consistent styling from app theme

**Navigation Integration:**
- [ ] Add route to `lib/src/routes/app_routes.dart`
- [ ] Add navigation button/link from related screen
- [ ] Test bidirectional navigation
- [ ] Test back button functionality

**Testing:**
- [ ] Verify screen renders correctly
- [ ] Test all UI interactions
- [ ] Test navigation to/from screen
- [ ] Test on multiple device sizes

## ✅ Making an API Call

Process for integrating a new API endpoint:

**Backend Preparation:**
- [ ] Confirm endpoint URL with backend team
- [ ] Understand request/response format (JSON structure)
- [ ] Get authentication requirements (headers, tokens)
- [ ] Document error responses

**API Service Update:**
- [ ] Add method to `lib/src/core/api/api_service.dart`
- [ ] Use consistent naming convention
- [ ] Add proper error handling with custom exceptions
- [ ] Add request timeout handling
- [ ] Return typed data (not raw JSON)

**Model Creation:**
- [ ] Create model class to represent response
- [ ] Add `fromJson()` factory constructor
- [ ] Add `toJson()` method if needed
- [ ] Add null safety (use `required` where applicable)

**Screen Integration:**
- [ ] Import API service
- [ ] Call API method in `initState()` or on user action
- [ ] Show loading state while fetching
- [ ] Handle success response
- [ ] Handle error response with user-friendly message
- [ ] Update UI state with received data

**Testing:**
- [ ] Test with valid data
- [ ] Test with network error
- [ ] Test with server error (400, 500, etc.)
- [ ] Test timeout scenario
- [ ] Test on slow network (throttle in DevTools)
- [ ] Verify data displays correctly

## ✅ Creating a Reusable Widget

For widgets used across multiple screens:

**Planning:**
- [ ] Verify widget is truly reusable (used in 2+ places)
- [ ] Identify configurable parameters
- [ ] Design flexibility (colors, sizes, callbacks)

**Implementation:**
- [ ] Create file in `lib/src/widgets/widget_name.dart`
- [ ] Make widget generic with parameters
- [ ] Add documentation comments
- [ ] Support both required and optional parameters
- [ ] Handle edge cases (null values, empty states)

**Styling:**
- [ ] Use app theme colors (from `app_theme.dart`)
- [ ] Ensure consistent padding/margins
- [ ] Make responsive for different screen sizes
- [ ] Use `const` constructor when possible

**Testing:**
- [ ] Test with various parameter combinations
- [ ] Test with null values for optional parameters
- [ ] Test on different screen sizes
- [ ] Test with large content (text overflow, etc.)

**Documentation:**
- [ ] Add usage examples in code comments
- [ ] Document all parameters
- [ ] Document callbacks/events

## ✅ Fixing a Bug

Systematic approach to debugging:

**Reproduction:**
- [ ] Reproduce the bug consistently
- [ ] Document steps to reproduce
- [ ] Identify on which device/platform it occurs
- [ ] Check if it's reproducible with different data

**Investigation:**
- [ ] Check console logs (`flutter logs`)
- [ ] Use debugger breakpoints
- [ ] Add print statements if needed
- [ ] Check recent code changes
- [ ] Verify API response (use tools like Postman)

**Root Cause Analysis:**
- [ ] Identify where bug originates
- [ ] Check error handling code
- [ ] Review null safety issues
- [ ] Check state management logic

**Fixing:**
- [ ] Make minimal change to fix issue
- [ ] Test fix thoroughly
- [ ] Verify no side effects
- [ ] Test on multiple scenarios

**Verification:**
- [ ] Test on Android
- [ ] Test on iOS
- [ ] Test on Web
- [ ] Test with different data
- [ ] Re-test original reproduction steps

**Documentation:**
- [ ] Add comment explaining the fix
- [ ] Document if workaround applied
- [ ] Update issue tracking if used

## ✅ Code Review Checklist

Before committing your code, verify:

**Code Quality:**
- [ ] Code follows existing patterns
- [ ] No unused imports
- [ ] No commented-out code
- [ ] Consistent naming conventions
- [ ] Functions are not too long (< 50 lines)
- [ ] Classes have single responsibility
- [ ] No hardcoded strings (use constants)
- [ ] Proper error handling

**Flutter Best Practices:**
- [ ] Using `const` constructors where possible
- [ ] Proper widget composition
- [ ] No unnecessary rebuilds
- [ ] Proper lifecycle management
- [ ] Disposing resources correctly
- [ ] Using `final` where applicable

**Testing:**
- [ ] Feature works on Android
- [ ] Feature works on iOS
- [ ] Feature works on Web
- [ ] Different screen sizes tested
- [ ] Error scenarios tested
- [ ] No console warnings/errors

**Documentation:**
- [ ] Added comments for complex logic
- [ ] Updated docs if needed
- [ ] API endpoints documented
- [ ] Parameters/arguments documented

**Performance:**
- [ ] No obvious performance issues
- [ ] Images are optimized
- [ ] Lists use `.builder()` for large datasets
- [ ] API calls are reasonable (not too frequent)

**Security:**
- [ ] No hardcoded credentials
- [ ] Sensitive data stored securely
- [ ] Input validation implemented
- [ ] No sensitive data in logs

## ✅ Testing Checklist

Before marking feature as complete:

**Functionality:**
- [ ] Feature works as specified
- [ ] All user interactions work
- [ ] Data is displayed correctly
- [ ] Navigation works
- [ ] Back button works

**Error Handling:**
- [ ] API error shows user-friendly message
- [ ] Network timeout handled
- [ ] Empty state handled
- [ ] Invalid input shows validation error
- [ ] App doesn't crash on error

**Performance:**
- [ ] App responds quickly to user actions
- [ ] Lists scroll smoothly
- [ ] Images load without lag
- [ ] No memory leaks

**UI/UX:**
- [ ] UI looks good on different screen sizes
- [ ] Text is readable
- [ ] Buttons are easily tappable
- [ ] Consistent styling with app theme
- [ ] Loading states shown while fetching data

**Accessibility:**
- [ ] Text size is readable
- [ ] Colors have sufficient contrast
- [ ] Interactive elements are properly sized
- [ ] No flashing/rapid animations

**Multi-Platform:**
- [ ] Works on Android
- [ ] Works on iOS
- [ ] Works on Web
- [ ] Works on tablet
- [ ] Works in portrait and landscape

## ✅ Deployment Checklist

Before releasing to production:

**Code:**
- [ ] All bugs fixed
- [ ] No debug logs in code
- [ ] No TODO comments
- [ ] Code reviewed
- [ ] Tests passing

**App Configuration:**
- [ ] App version updated
- [ ] Build number incremented
- [ ] Correct API endpoint configured
- [ ] Analytics enabled if needed
- [ ] Crash reporting enabled

**Assets:**
- [ ] App icon set correctly
- [ ] Splash screen looks good
- [ ] All images optimized
- [ ] Icons for different sizes included

**Platform-Specific:**
- [ ] Android: App signed with correct keystore
- [ ] Android: ProGuard rules configured if needed
- [ ] iOS: Provisioning profiles updated
- [ ] iOS: Bundle ID correct
- [ ] Web: Build optimized

**Testing:**
- [ ] Full app flow tested
- [ ] All screens tested
- [ ] API endpoints verified working
- [ ] Tested on real device (not just emulator)

**Documentation:**
- [ ] Release notes updated
- [ ] Changelog updated
- [ ] Known issues documented

**Monitoring:**
- [ ] Analytics configured
- [ ] Crash reporting working
- [ ] Error logs accessible
- [ ] User feedback mechanism available

## ✅ Code Refactoring Checklist

When refactoring code:

**Before Refactoring:**
- [ ] Have comprehensive test coverage
- [ ] Make incremental changes
- [ ] Commit current state to git
- [ ] Document original behavior

**During Refactoring:**
- [ ] Keep refactoring focused
- [ ] Don't mix refactoring with new features
- [ ] Maintain existing API (if public)
- [ ] Update documentation as you go

**After Refactoring:**
- [ ] All tests pass
- [ ] Code still works the same way
- [ ] Performance not degraded
- [ ] No new warnings
- [ ] Code review completed

## ✅ Updating Dependencies

When updating packages:

**Preparation:**
- [ ] Commit current code to git
- [ ] Note current dependency versions
- [ ] Check package changelog for breaking changes

**Update:**
- [ ] Update one package at a time
- [ ] Run `flutter pub get`
- [ ] Run `flutter analyze`
- [ ] Test the app thoroughly

**Verification:**
- [ ] No breaking changes
- [ ] All features work
- [ ] No new warnings/errors
- [ ] Performance acceptable
- [ ] Commit changes

## ✅ Handling Git

Standard git workflow:

**Starting Work:**
- [ ] Pull latest from main branch: `git pull origin main`
- [ ] Create feature branch: `git checkout -b feature/feature-name`
- [ ] Make sure branch name is descriptive

**During Development:**
- [ ] Commit frequently with clear messages
- [ ] Use meaningful commit messages
- [ ] Don't commit debug code

**Before Pushing:**
- [ ] Pull latest changes: `git pull origin main`
- [ ] Resolve any conflicts
- [ ] Run tests
- [ ] Verify code quality

**After Pushing:**
- [ ] Create Pull Request with description
- [ ] Link to relevant issues
- [ ] Wait for code review
- [ ] Address review comments
- [ ] Merge when approved

---

## 🔗 Quick Links

- [README.md](README.md) - Project overview
- [GETTING_STARTED.md](GETTING_STARTED.md) - New developer setup
- [PROJECT_DOCUMENTATION.md](PROJECT_DOCUMENTATION.md) - Complete documentation
- [ARCHITECTURE.md](ARCHITECTURE.md) - Technical architecture
- [app_routes.dart](lib/src/routes/app_routes.dart) - All routes
- [api_service.dart](lib/src/core/api/api_service.dart) - API calls

---

## 💡 Pro Tips

1. **Use DevTools** - `flutter pub global activate devtools`
2. **Hot Reload** - Press 'r' while running to reload instantly
3. **DevTools Inspector** - Inspect widget tree for layout issues
4. **Breakpoints** - Debug issues efficiently with breakpoints
5. **Logs** - Run `flutter logs` to see real-time logs
6. **Format Code** - Run `dart format lib/` before committing
7. **Analyze** - Run `flutter analyze` to find issues
8. **Test First** - Write tests before implementing features


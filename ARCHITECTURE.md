# Architecture Guide - My App

This document provides detailed technical architecture information for developers.

## 📐 Architecture Overview

The application follows a **Feature-Based MVVM (Model-View-ViewModel) Architecture** with clear separation of concerns.

```
┌─────────────────────────────────────────────┐
│          Presentation Layer (UI)            │
│  ├─ Screens/Pages (Features)               │
│  ├─ Widgets (Reusable Components)          │
│  └─ Routes (Navigation)                    │
└─────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────┐
│       Business Logic Layer (Services)       │
│  ├─ State Management                       │
│  ├─ Data Processing                        │
│  └─ Validation                             │
└─────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────┐
│        Data Layer (Core Services)           │
│  ├─ API Service                            │
│  ├─ Local Storage                          │
│  └─ Models/Entities                        │
└─────────────────────────────────────────────┘
```

## 🏗️ Layered Structure

### 1. Presentation Layer (`lib/src/features/` & `lib/src/widgets/`)

**Purpose:** Display data and handle user interactions

**Components:**
- **Screens/Pages** - Full-screen views for each feature
- **Widgets** - Reusable UI components (buttons, forms, etc.)
- **State Management** - Manage UI state (provider, bloc, riverpod, etc.)

**Example:**
```dart
// lib/src/features/admission/admission_enquiries.dart
class AdmissionEnquiries extends StatefulWidget {
  @override
  _AdmissionEnquiriesState createState() => _AdmissionEnquiriesState();
}

class _AdmissionEnquiriesState extends State<AdmissionEnquiries> {
  // State management
  List<Enquiry> enquiries = [];
  bool isLoading = false;

  @override
  void initState() {
    _loadEnquiries();
  }

  Future<void> _loadEnquiries() async {
    setState(() => isLoading = true);
    try {
      enquiries = await apiService.fetchEnquiries();
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // UI rendering
  }
}
```

### 2. Business Logic Layer

**Purpose:** Handle data processing, validation, and business rules

**Responsibilities:**
- Data transformation
- Input validation
- Complex calculations
- State management
- Error handling

**Example:**
```dart
class EnquiryValidator {
  static String? validateEmail(String email) {
    if (email.isEmpty) return 'Email is required';
    if (!email.contains('@')) return 'Invalid email format';
    return null;
  }

  static String? validatePhoneNumber(String phone) {
    if (phone.isEmpty) return 'Phone number is required';
    if (phone.length < 10) return 'Invalid phone number';
    return null;
  }
}
```

### 3. Data Layer (`lib/src/core/`)

**Purpose:** Handle all data operations and external communication

**Components:**

#### a) API Service (`core/api/api_service.dart`)
```dart
class ApiService {
  final String baseUrl = 'https://api.example.com';
  
  // HTTP client setup
  final http.Client _client = http.Client();

  // API Methods
  Future<List<Enquiry>> fetchEnquiries() async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/enquiries'),
        headers: {'Authorization': 'Bearer $token'},
      );
      
      if (response.statusCode == 200) {
        return parseEnquiries(response.body);
      } else {
        throw ApiException('Failed to fetch enquiries');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Enquiry> createEnquiry(Enquiry enquiry) async {
    // POST request
  }

  Future<void> updateEnquiry(String id, Enquiry enquiry) async {
    // PUT request
  }

  Future<void> deleteEnquiry(String id) async {
    // DELETE request
  }
}
```

#### b) Secure Storage (`core/storage/secure_storage.dart`)
```dart
class SecureStorage {
  // Store sensitive data
  Future<void> saveToken(String token) async {
    // Encrypted storage
  }

  Future<String?> getToken() async {
    // Retrieve encrypted token
  }

  Future<void> removeToken() async {
    // Clear token
  }

  Future<void> saveCredentials(String username, String password) async {
    // Securely store login credentials
  }
}
```

#### c) Models/Entities
```dart
class Enquiry {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String status; // pending, approved, rejected
  final DateTime createdAt;

  Enquiry({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.status,
    required this.createdAt,
  });

  // Conversion methods
  factory Enquiry.fromJson(Map<String, dynamic> json) {
    return Enquiry(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
```

## 🔄 Data Flow

### Complete User Interaction Flow

```
1. User Action
   ↓
2. Event Triggered (Button tap, form submit)
   ↓
3. Business Logic (Validation, Processing)
   ↓
4. API Call (via ApiService)
   ↓
5. Backend Response
   ↓
6. Data Storage (Secure Storage / Local Cache)
   ↓
7. State Update (setState, provider, etc.)
   ↓
8. UI Rebuild (Widget rerenders with new data)
   ↓
9. User Sees Result
```

### Example: Creating a New Enquiry

```dart
// 1. User fills form and taps "Submit"
onPressed: () async {
  // 2. Validation (Business Logic)
  if (!_validateForm()) return;
  
  // 3. Show loading
  setState(() => isLoading = true);
  
  try {
    // 4. Create enquiry model
    final enquiry = Enquiry(
      name: nameController.text,
      email: emailController.text,
      phone: phoneController.text,
      status: 'pending',
      createdAt: DateTime.now(),
    );
    
    // 5. API Call (Data Layer)
    final result = await apiService.createEnquiry(enquiry);
    
    // 6. Store in local storage
    await secureStorage.saveEnquiry(result);
    
    // 7. Update UI State
    setState(() {
      enquiries.add(result);
      isLoading = false;
    });
    
    // 8. Navigate or show success
    _showSuccess('Enquiry created successfully');
    
  } catch (e) {
    // Error handling
    _showError(e.toString());
    setState(() => isLoading = false);
  }
}
```

## 🗂️ Feature Structure

Each feature follows a consistent pattern:

```
feature_name/
├── main_screen.dart           # Main screen/page
├── sub_screen_1.dart          # Related screens
├── sub_screen_2.dart
├── models/                    # Data models (if feature-specific)
│   └── feature_model.dart
└── services/                  # Feature-specific services (if needed)
    └── feature_service.dart
```

### Feature Example: Admission

```
admission/
├── adm_dashboard.dart         # Main admission dashboard
├── admission_enquiries.dart   # View all enquiries
├── admission_raise_enquiry.dart # Create new enquiry
├── adm_enq_detail.dart        # View enquiry details
└── admission_conversionreport.dart # Conversion analytics
```

## 🎯 Core Services Architecture

### API Service Pattern

```dart
class ApiService {
  // Singleton instance
  static final ApiService _instance = ApiService._internal();
  
  factory ApiService() {
    return _instance;
  }
  
  ApiService._internal();

  // Configuration
  final String baseUrl = 'https://api.example.com';
  String? _authToken;

  // Authorization
  void setAuthToken(String token) {
    _authToken = token;
  }

  // Headers builder
  Map<String, String> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      if (_authToken != null) 'Authorization': 'Bearer $_authToken',
    };
  }

  // Generic GET method
  Future<T> get<T>(
    String endpoint,
    T Function(dynamic) parser,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: _buildHeaders(),
      ).timeout(Duration(seconds: 30));

      if (response.statusCode == 200) {
        return parser(jsonDecode(response.body));
      } else if (response.statusCode == 401) {
        // Handle unauthorized
        throw UnauthorizedException();
      } else {
        throw ServerException('Failed to fetch data');
      }
    } on TimeoutException {
      throw NetworkException('Request timeout');
    } catch (e) {
      rethrow;
    }
  }

  // Similar methods for POST, PUT, DELETE, PATCH
}
```

## 🔐 Security Architecture

### Token Management
```dart
// Store token after login
await secureStorage.saveToken(loginResponse.token);

// Include token in API requests
Map<String, String> _buildHeaders() {
  final token = secureStorage.getToken(); // Retrieve securely
  return {
    'Authorization': 'Bearer $token',
  };
}

// Clear token on logout
await secureStorage.removeToken();
```

### Error Handling
```dart
// Custom exceptions
class ApiException implements Exception {
  final String message;
  ApiException(this.message);
}

class UnauthorizedException implements Exception {}

class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);
}

// Error handling in screens
try {
  final data = await apiService.fetchData();
} on UnauthorizedException {
  // Navigate to login
  Navigator.pushNamed(context, AppRoutes.login);
} on NetworkException catch (e) {
  _showError('Network error: ${e.message}');
} on ApiException catch (e) {
  _showError('API error: ${e.message}');
} catch (e) {
  _showError('Unknown error: $e');
}
```

## 🧩 Widget Composition

### Reusable Widget Pattern

```dart
// lib/src/widgets/modern_input.dart
class ModernInput extends StatefulWidget {
  final String label;
  final String? hint;
  final TextInputType keyboardType;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final TextEditingController? controller;

  const ModernInput({
    required this.label,
    this.hint,
    this.keyboardType = TextInputType.text,
    this.onChanged,
    this.validator,
    this.controller,
  });

  @override
  _ModernInputState createState() => _ModernInputState();
}

class _ModernInputState extends State<ModernInput> {
  late TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    _controller = widget.controller ?? TextEditingController();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label),
        SizedBox(height: 8),
        TextField(
          controller: _controller,
          keyboardType: widget.keyboardType,
          onChanged: (value) {
            final error = widget.validator?.call(value);
            setState(() => _error = error);
            widget.onChanged?.call(value);
          },
          decoration: InputDecoration(
            hintText: widget.hint,
            errorText: _error,
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }
}
```

### Using Widgets
```dart
// In feature screens
ModernInput(
  label: 'Name',
  hint: 'Enter full name',
  validator: (value) {
    if (value?.isEmpty ?? true) return 'Name is required';
    return null;
  },
  onChanged: (value) {
    enquiry.name = value;
  },
)
```

## 📊 State Management Recommendations

### Option 1: Simple setState (For small features)
```dart
class SimpleFeatureScreen extends StatefulWidget {
  @override
  _SimpleFeatureScreenState createState() => _SimpleFeatureScreenState();
}

class _SimpleFeatureScreenState extends State<SimpleFeatureScreen> {
  List<Item> items = [];
  bool isLoading = false;

  void _loadItems() {
    setState(() => isLoading = true);
    // Load items
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return isLoading ? LoadingWidget() : ListView(...);
  }
}
```

### Option 2: Provider (For medium complexity)
```dart
// Define provider
final itemsProvider = FutureProvider<List<Item>>((ref) async {
  return await apiService.fetchItems();
});

// Use in widget
class ItemsList extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsyncValue = ref.watch(itemsProvider);
    
    return itemsAsyncValue.when(
      data: (items) => ListView(...),
      loading: () => LoadingWidget(),
      error: (err, stack) => ErrorWidget(),
    );
  }
}
```

### Option 3: BLoC (For complex features)
```dart
class ItemsBloc extends Bloc<ItemsEvent, ItemsState> {
  ItemsBloc() : super(ItemsInitial()) {
    on<FetchItems>(_onFetchItems);
  }

  Future<void> _onFetchItems(FetchItems event, Emitter<ItemsState> emit) async {
    emit(ItemsLoading());
    try {
      final items = await apiService.fetchItems();
      emit(ItemsLoaded(items));
    } catch (e) {
      emit(ItemsError(e.toString()));
    }
  }
}
```

## 🔍 Dependency Injection

### Service Locator Pattern
```dart
// Initialize services
void setupServiceLocator() {
  getIt.registerSingleton<ApiService>(ApiService());
  getIt.registerSingleton<SecureStorage>(SecureStorage());
  getIt.registerSingleton<AnalyticsService>(AnalyticsService());
}

// Use in screens
final apiService = getIt<ApiService>();
final storage = getIt<SecureStorage>();
```

## 🧪 Testing Architecture

### Unit Test Example
```dart
test('Enquiry validation should reject invalid email', () {
  expect(
    EnquiryValidator.validateEmail('invalid'),
    isNotNull,
  );
});

test('Enquiry validation should accept valid email', () {
  expect(
    EnquiryValidator.validateEmail('test@example.com'),
    isNull,
  );
});
```

### Widget Test Example
```dart
testWidgets('AdmissionEnquiries loads and displays enquiries', (tester) async {
  await tester.pumpWidget(MyApp());
  await tester.pumpAndSettle();
  
  expect(find.text('Admission Enquiries'), findsOneWidget);
  expect(find.byType(ListView), findsOneWidget);
});
```

## 📈 Performance Considerations

### 1. Image Optimization
- Use cached images
- Implement image lazy loading
- Use appropriate image sizes

### 2. List Performance
```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ItemTile(item: items[index]),
)
```

### 3. Memory Management
- Dispose controllers and listeners
- Clean up resources in `dispose()`
- Use `const` constructors

### 4. Network Optimization
- Implement caching
- Use request debouncing
- Compress data
- Use pagination for large lists

## 🎓 Best Practices

1. **Separation of Concerns** - Keep UI, logic, and data separate
2. **DRY Principle** - Don't Repeat Yourself, use shared widgets
3. **Error Handling** - Always handle errors gracefully
4. **Type Safety** - Use strong typing
5. **Documentation** - Comment complex logic
6. **Testing** - Write unit and widget tests
7. **Performance** - Optimize rendering and network calls
8. **Security** - Store sensitive data securely
9. **Naming** - Use clear, descriptive names
10. **Consistency** - Follow established patterns

---

**For practical examples and detailed implementation, refer to [PROJECT_DOCUMENTATION.md](PROJECT_DOCUMENTATION.md)**


# Full-Stack Integration Guide - My App

Complete guide for integrating Flutter Frontend with FastAPI Backend

## 📋 Table of Contents

1. [System Architecture](#system-architecture)
2. [Technology Stack](#technology-stack)
3. [Complete Setup](#complete-setup)
4. [Frontend-Backend Communication](#frontend-backend-communication)
5. [Data Models & Types](#data-models--types)
6. [Authentication Flow](#authentication-flow)
7. [API Integration Examples](#api-integration-examples)
8. [Error Handling](#error-handling)
9. [Development Workflow](#development-workflow)
10. [Testing Both Layers](#testing-both-layers)
11. [Deployment](#deployment)

---

## System Architecture

### Complete System Overview

```
┌─────────────────────────────────────┐
│      Flutter Mobile App              │
│  (Android, iOS, Web, Windows, etc.)  │
│                                     │
│  ├─ UI Layer (Widgets)              │
│  ├─ Business Logic                  │
│  └─ API Service Client              │
└──────────────────┬──────────────────┘
                   │
              HTTP/REST
              (GraphQL)
                   │
┌──────────────────▼──────────────────┐
│       FastAPI Backend                │
│  (Python, GraphQL, PostgreSQL)       │
│                                     │
│  ├─ GraphQL API Layer               │
│  ├─ Business Logic                  │
│  ├─ Authentication (JWT)            │
│  └─ Database Access                 │
└──────────────────┬──────────────────┘
                   │
              JDBC/TCP
                   │
┌──────────────────▼──────────────────┐
│    PostgreSQL Database               │
│  (Tables, Relationships, Indexes)    │
└─────────────────────────────────────┘
```

### Key Communication Points

1. **Frontend → Backend:** HTTP POST (GraphQL queries/mutations)
2. **Backend → Frontend:** JSON responses
3. **File Transfers:** Multipart form data
4. **Authentication:** JWT tokens in headers
5. **Real-time Updates:** WebSocket (optional, can be added)

---

## Technology Stack

### Frontend (Flutter)

```
Flutter 3.x
├─ Dart language
├─ UI Framework
├─ HTTP Client (http, dio)
├─ State Management
├─ Local Storage (secure_storage)
└─ File Handling
```

### Backend (FastAPI)

```
Python 3.8+
├─ FastAPI Framework
├─ Strawberry GraphQL
├─ PostgreSQL Database
├─ JWT Authentication
├─ File Storage
└─ CORS Middleware
```

### Database (PostgreSQL)

```
PostgreSQL 12+
├─ User Management Tables
├─ School Data
├─ Book Management
├─ Fee Management
├─ Ticket System
└─ Authentication Tables
```

---

## Complete Setup

### Part 1: Backend Setup (FastAPI)

**Location:** `C:\Users\Admin\OneDrive\Desktop\my_app_backend`

```bash
# 1. Navigate to backend
cd C:\Users\Admin\OneDrive\Desktop\my_app_backend

# 2. Create virtual environment
python -m venv venv
venv\Scripts\activate

# 3. Install dependencies
pip install -r requirements.txt

# 4. Configure .env
# Create .env file with database credentials
# DB_NAME, DB_USER, DB_PASSWORD, DB_HOST, DB_PORT

# 5. Start backend server
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

**Backend running at:** `http://localhost:8000`  
**GraphQL endpoint:** `http://localhost:8000/graphql`

### Part 2: Database Setup (PostgreSQL)

```bash
# 1. Install PostgreSQL (if not already installed)

# 2. Create database and user
psql -U postgres
CREATE DATABASE my_app_db;
CREATE USER app_user WITH PASSWORD 'password';
GRANT ALL PRIVILEGES ON DATABASE my_app_db TO app_user;
```

### Part 3: Frontend Setup (Flutter)

**Location:** `C:\Users\Admin\my_app`

```bash
# 1. Navigate to frontend
cd C:\Users\Admin\my_app

# 2. Install dependencies
flutter pub get

# 3. Configure API endpoint
# Edit: lib/src/core/api/api_service.dart
# Set baseUrl = "http://10.0.2.2:8000"  # For Android emulator
#         or = "http://localhost:8000"  # For iOS simulator or web

# 4. Run app
flutter run
```

---

## Frontend-Backend Communication

### How Requests Work

```
User Action in Flutter
         ↓
Validate Input (Business Logic)
         ↓
Build GraphQL Query/Mutation
         ↓
Add Authorization Header (JWT Token)
         ↓
Send HTTP POST to Backend
         ↓
Backend Validates Request
         ↓
Backend Executes Query/Mutation
         ↓
Backend Queries PostgreSQL Database
         ↓
Backend Returns JSON Response
         ↓
Flutter Receives Response
         ↓
Parse JSON to Dart Models
         ↓
Update UI State
         ↓
User Sees Results
```

### Example: Complete User Flow (Login)

**Step 1: User taps Login button (Flutter)**
```dart
// lib/src/features/auth/login_screen.dart
onPressed: () async {
  final email = emailController.text;
  final password = passwordController.text;
  
  try {
    final result = await apiService.login(email, password);
    // result contains: success, userId, token, message
  } catch (e) {
    _showError(e.toString());
  }
}
```

**Step 2: API Service prepares request (Flutter)**
```dart
// lib/src/core/api/api_service.dart
Future<LoginResponse> login(String email, String password) async {
  const String query = '''
    mutation {
      login(email: "$email", password: "$password") {
        success
        userId
        token
        message
      }
    }
  ''';
  
  final response = await http.post(
    Uri.parse('$baseUrl/graphql'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'query': query}),
  );
  
  return LoginResponse.fromJson(response.body);
}
```

**Step 3: Backend receives request (FastAPI)**
```python
# my_app_backend/graphql_api/mutation.py
@strawberry.mutation
def login(self, email: str, password: str) -> LoginResponse:
    conn = get_connection()
    cur = conn.cursor()
    
    # Query database for user
    cur.execute("""
        SELECT ai.user_id, ai.secret2, u.user_type_id
        FROM auth_identities ai
        JOIN users u ON u.id = ai.user_id
        WHERE ai.type = 'email_password' AND ai.secret = %s
    """, (email.strip(),))
    
    row = cur.fetchone()
    
    if row and verify_password(password, row[1]):
        # Password correct - generate token
        token = create_access_token(row[0])
        return LoginResponse(success=1, userId=row[0], token=token, message="Login successful")
    else:
        return LoginResponse(success=0, userId=None, token=None, message="Invalid credentials")
```

**Step 4: Backend returns response (FastAPI)**
```json
{
  "data": {
    "login": {
      "success": 1,
      "userId": 42,
      "token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9...",
      "message": "Login successful"
    }
  }
}
```

**Step 5: Frontend stores token (Flutter)**
```dart
// lib/src/core/storage/secure_storage.dart
await secureStorage.saveToken(result.token);

// And updates UI
setState(() {
  isLoggedIn = true;
  userId = result.userId;
});

// Navigate to dashboard
Navigator.pushNamed(context, AppRoutes.dashboard);
```

---

## Data Models & Types

### Frontend Models (Dart)

Located in: `lib/src/core/models/`

```dart
// User model
class User {
  final int id;
  final String name;
  final String email;
  final String userType;
  final String? profileImage;
  
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      userType: json['userType'],
      profileImage: json['profileImage'],
    );
  }
}

// Enquiry model
class Enquiry {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String status;
  final DateTime createdAt;
  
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
}
```

### Backend Types (Strawberry GraphQL)

Located in: `my_app_backend/graphql_api/types.py`

```python
@strawberry.type
class User:
    id: int
    name: str
    email: str
    user_type: str
    profile_image: str | None

@strawberry.type
class Enquiry:
    id: int
    name: str
    email: str
    phone: str
    status: str
    created_at: str

@strawberry.type
class LoginResponse:
    success: int
    user_id: int | None
    token: str | None
    message: str
```

### Type Mapping

| Backend (Python/GraphQL) | Frontend (Dart) | Database (PostgreSQL) |
|--------------------------|-----------------|----------------------|
| `int` | `int` | `INTEGER` |
| `str` | `String` | `VARCHAR` |
| `float` | `double` | `DECIMAL` |
| `bool` | `bool` | `BOOLEAN` |
| `str \| None` | `String?` | `VARCHAR NULL` |
| `datetime` | `DateTime` | `TIMESTAMP` |

---

## Authentication Flow

### Complete JWT Authentication

```
1. User Login
   ├─ Enter email & password
   ├─ Frontend sends to backend
   └─ Backend validates in database

2. Password Verification
   ├─ Backend checks bcrypt hash
   ├─ If valid, generates JWT token
   └─ Returns token + user info

3. Token Storage
   ├─ Flutter receives token
   ├─ Stores in secure storage
   └─ Removes from memory

4. Authenticated Requests
   ├─ Every request includes token in header
   ├─ Backend verifies token validity
   └─ Processes request if valid

5. Token Expiration
   ├─ Token expires after set time (e.g., 30 min)
   ├─ Frontend checks expiration
   ├─ If expired, user must login again
   └─ New token issued on re-login
```

### Implementation in Flutter

**Storing Token:**
```dart
// lib/src/core/storage/secure_storage.dart
Future<void> saveToken(String token) async {
  await FlutterSecureStorage().write(
    key: 'jwt_token',
    value: token,
  );
}

Future<String?> getToken() async {
  return await FlutterSecureStorage().read(key: 'jwt_token');
}
```

**Using Token in Requests:**
```dart
// lib/src/core/api/api_service.dart
Future<Map<String, dynamic>> executeQuery(String query) async {
  final token = await secureStorage.getToken();
  
  final response = await http.post(
    Uri.parse('$baseUrl/graphql'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',  // ✅ Token in header
    },
    body: jsonEncode({'query': query}),
  );
  
  if (response.statusCode == 401) {
    // Token invalid or expired
    await logout();
    navigateToLogin();
  }
  
  return jsonDecode(response.body);
}
```

### Implementation in FastAPI

**Creating Token:**
```python
# my_app_backend/graphql_api/config.py
from datetime import datetime, timedelta
import jwt

def create_access_token(user_id: int, expires_in_minutes: int = 30):
    payload = {
        'sub': str(user_id),
        'exp': datetime.utcnow() + timedelta(minutes=expires_in_minutes),
        'iat': datetime.utcnow(),
    }
    return jwt.encode(payload, SECRET_KEY, algorithm=ALGORITHM)
```

**Verifying Token:**
```python
def verify_token(token: str) -> dict:
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        user_id = payload.get('sub')
        if user_id is None:
            raise ValueError("Invalid token")
        return {'user_id': int(user_id)}
    except jwt.ExpiredSignatureError:
        raise ValueError("Token expired")
    except jwt.InvalidTokenError:
        raise ValueError("Invalid token")
```

---

## API Integration Examples

### Example 1: Fetch User Profile

**Frontend (Flutter):**
```dart
// Query to get current user profile
const query = '''
  query {
    userProfile {
      id
      name
      email
      userType
      profileImage
    }
  }
''';

final response = await apiService.executeQuery(query);
final user = User.fromJson(response['data']['userProfile']);
```

**Backend (FastAPI):**
```python
@strawberry.type
class Query:
    @strawberry.field
    def user_profile(self, info) -> User:
        # info.context contains authenticated user
        user_id = extract_user_id_from_token(info)
        conn = get_connection()
        cur = conn.cursor()
        
        cur.execute(
            "SELECT id, name, email, user_type, profile_image FROM users WHERE id = %s",
            (user_id,)
        )
        row = cur.fetchone()
        return User(id=row[0], name=row[1], email=row[2], user_type=row[3], profile_image=row[4])
```

### Example 2: Create Admission Enquiry

**Frontend (Flutter):**
```dart
const mutation = '''
  mutation {
    createEnquiry(
      name: "John Doe",
      email: "john@example.com",
      phone: "1234567890",
      message: "Interested in admission"
    ) {
      id
      status
      createdAt
    }
  }
''';

final response = await apiService.executeQuery(mutation);
final enquiry = Enquiry.fromJson(response['data']['createEnquiry']);
```

**Backend (FastAPI):**
```python
@strawberry.type
class Mutation:
    @strawberry.mutation
    def create_enquiry(self, name: str, email: str, phone: str, message: str) -> Enquiry:
        conn = get_connection()
        cur = conn.cursor()
        
        cur.execute("""
            INSERT INTO admission_enquiries (name, email, phone, message, status, created_at)
            VALUES (%s, %s, %s, %s, 'pending', NOW())
            RETURNING id, status, created_at
        """, (name, email, phone, message))
        
        row = cur.fetchone()
        conn.commit()
        
        return Enquiry(
            id=row[0],
            name=name,
            email=email,
            phone=phone,
            status=row[1],
            created_at=row[2].isoformat()
        )
```

### Example 3: File Upload (Profile Picture)

**Frontend (Flutter):**
```dart
// Select image
final File imageFile = await picker.pickImage(source: ImageSource.gallery);

// Prepare multipart request
final request = http.MultipartRequest(
  'POST',
  Uri.parse('$baseUrl/upload-profile/$userId'),
);

request.headers['Authorization'] = 'Bearer $token';
request.files.add(
  http.MultipartFile.fromBytes(
    'file',
    await imageFile.readAsBytes(),
    filename: 'profile.jpg',
  ),
);

final response = await request.send();
final result = jsonDecode(await response.stream.bytesToString());
```

**Backend (FastAPI):**
```python
@app.post("/upload-profile/{user_id}")
def upload_profile(user_id: int, file: UploadFile = File(...)):
    if not file.content_type.startswith("image/"):
        return {"error": "Only image files allowed"}
    
    os.makedirs(UPLOAD_DIR, exist_ok=True)
    
    ext = file.filename.split(".")[-1] if "." in file.filename else "jpg"
    file_name = f"user_{user_id}.{ext}"
    file_path = os.path.join(UPLOAD_DIR, file_name)
    
    with open(file_path, "wb") as f:
        f.write(file.file.read())
    
    relative_path = f"uploads/profile_images/{file_name}"
    
    conn = get_connection()
    cur = conn.cursor()
    cur.execute(
        "UPDATE users SET profile_image = %s WHERE id = %s",
        (relative_path, user_id),
    )
    conn.commit()
    
    return {"success": True, "path": relative_path}
```

---

## Error Handling

### Error Handling in Frontend

```dart
// Comprehensive error handling
Future<void> _loadData() async {
  setState(() => isLoading = true);
  
  try {
    final data = await apiService.fetchData();
    setState(() => this.data = data);
    
  } on UnauthorizedException {
    // Token expired or invalid
    await logout();
    Navigator.pushNamed(context, AppRoutes.login);
    _showError('Session expired. Please login again.');
    
  } on NetworkException catch (e) {
    // Network error
    _showError('Network error: ${e.message}');
    
  } on ApiException catch (e) {
    // API returned error
    _showError('Error: ${e.message}');
    
  } catch (e) {
    // Unexpected error
    _showError('An unexpected error occurred');
    print('Error: $e'); // For debugging
    
  } finally {
    setState(() => isLoading = false);
  }
}
```

### Error Handling in Backend

```python
# Comprehensive error handling
@strawberry.mutation
def create_user(self, email: str, password: str) -> UserResponse:
    try:
        # Validate input
        if not email or not password:
            raise ValueError("Email and password are required")
        
        # Check if user exists
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("SELECT id FROM users WHERE email = %s", (email,))
        if cur.fetchone():
            return UserResponse(success=False, message="Email already exists")
        
        # Create user
        cur.execute(
            "INSERT INTO users (email, password_hash) VALUES (%s, %s) RETURNING id",
            (email, hash_password(password))
        )
        user_id = cur.fetchone()[0]
        conn.commit()
        
        return UserResponse(success=True, user_id=user_id, message="User created")
        
    except Exception as e:
        conn.rollback() if conn else None
        return UserResponse(success=False, message=f"Error: {str(e)}")
```

### Common Errors & Solutions

| Error | Cause | Solution |
|-------|-------|----------|
| 401 Unauthorized | Invalid/expired token | Re-login to get new token |
| 404 Not Found | Endpoint doesn't exist | Check endpoint URL |
| 500 Internal Server Error | Backend bug | Check backend logs |
| CORS Error | Frontend not allowed | Check CORS config in FastAPI |
| Connection Refused | Backend not running | Start backend server |
| Timeout | Network slow/server slow | Increase timeout or optimize |

---

## Development Workflow

### Typical Day: Adding a New Feature

```
1. Plan (30 min)
   - Identify what user data is needed
   - Plan database changes (if any)
   - Design API endpoints (GraphQL queries/mutations)

2. Backend Development (2-3 hours)
   - Add GraphQL types in types.py
   - Implement query/mutation in query.py/mutation.py
   - Write database queries
   - Test in GraphQL playground
   - Add error handling

3. Frontend Development (2-3 hours)
   - Create models matching backend types
   - Implement API calls in api_service.dart
   - Create UI screens using new data
   - Test with backend running
   - Add error handling

4. Integration Testing (1 hour)
   - Test complete flow end-to-end
   - Test error scenarios
   - Test on different devices/platforms
   - Load testing with large datasets

5. Documentation (30 min)
   - Document new endpoints
   - Update API documentation
   - Add comments in code
   - Update this guide if needed
```

### Git Workflow

**Backend changes:**
```bash
cd C:\Users\Admin\OneDrive\Desktop\my_app_backend
git add .
git commit -m "feat: Add new GraphQL query for user profile"
git push origin develop
```

**Frontend changes:**
```bash
cd C:\Users\Admin\my_app
git add .
git commit -m "feat: Implement user profile screen"
git push origin develop
```

---

## Testing Both Layers

### Backend Unit Testing

```python
# test_api.py
import pytest
from main import app
from fastapi.testclient import TestClient

client = TestClient(app)

def test_login_valid_credentials():
    response = client.post("/graphql", json={
        "query": '''
            mutation {
                login(email: "test@example.com", password: "password123") {
                    success
                    token
                }
            }
        '''
    })
    assert response.status_code == 200
    data = response.json()
    assert data['data']['login']['success'] == 1
    assert data['data']['login']['token'] is not None

def test_login_invalid_credentials():
    response = client.post("/graphql", json={
        "query": '''
            mutation {
                login(email: "test@example.com", password: "wrongpassword") {
                    success
                    message
                }
            }
        '''
    })
    data = response.json()
    assert data['data']['login']['success'] == 0
```

### Frontend Widget Testing

```dart
// test/features/auth/login_test.dart
void main() {
  testWidgets('Login screen shows error on invalid credentials', (tester) async {
    await tester.pumpWidget(MyApp());
    
    // Enter invalid credentials
    await tester.enterText(find.byType(TextField).first, 'invalid@email.com');
    await tester.enterText(find.byType(TextField).last, 'wrongpassword');
    
    // Tap login button
    await tester.tap(find.byType(RaisedButton));
    await tester.pumpAndSettle();
    
    // Verify error message shown
    expect(find.text('Invalid credentials'), findsOneWidget);
  });
}
```

### Integration Testing

```dart
// test/integration/auth_flow_test.dart
void main() {
  testWidgets('Complete login flow', (tester) async {
    // Start app
    await tester.pumpWidget(MyApp());
    
    // Verify login screen shown
    expect(find.byType(LoginScreen), findsOneWidget);
    
    // Enter credentials
    await tester.enterText(find.byType(TextField).first, 'user@example.com');
    await tester.enterText(find.byType(TextField).last, 'password123');
    
    // Tap login
    await tester.tap(find.byType(RaisedButton));
    await tester.pumpAndSettle(Duration(seconds: 5));
    
    // Verify redirected to dashboard
    expect(find.byType(Dashboard), findsOneWidget);
  });
}
```

---

## Deployment

### Production Checklist

**Backend:**
- [ ] Update `.env` with production database
- [ ] Set `DEBUG=False`
- [ ] Use Gunicorn/Docker instead of development server
- [ ] Configure HTTPS/SSL
- [ ] Set up database backups
- [ ] Enable logging and monitoring
- [ ] Configure rate limiting
- [ ] Test with production data

**Frontend:**
- [ ] Update API endpoint to production URL
- [ ] Build release APK/IPA/AAB
- [ ] Sign with production keystore
- [ ] Test on multiple real devices
- [ ] Set up error tracking (Sentry)
- [ ] Configure analytics

**Database:**
- [ ] Regular backups scheduled
- [ ] Monitoring and alerting setup
- [ ] Performance optimization
- [ ] Security hardening

### Deploying Backend

**Option 1: Traditional Server**
```bash
# SSH into server
ssh user@production-server.com

# Pull latest code
git pull origin main

# Install dependencies
pip install -r requirements.txt

# Run with Gunicorn
gunicorn main:app --workers 4 --worker-class uvicorn.workers.UvicornWorker --bind 0.0.0.0:8000

# Keep running with systemd/supervisor
```

**Option 2: Docker**
```bash
# Build image
docker build -t my-app-backend:latest .

# Run container
docker run -d \
  -p 8000:8000 \
  -e DB_NAME=prod_db \
  -e DB_USER=app_user \
  -e DB_PASSWORD=secure_password \
  --name my-app-backend \
  my-app-backend:latest
```

### Deploying Frontend

**Android:**
```bash
flutter build appbundle --release
# Upload to Google Play Store
```

**iOS:**
```bash
flutter build ios --release
# Upload to App Store
```

**Web:**
```bash
flutter build web --release
# Deploy to web server (nginx, Firebase hosting, etc.)
```

---

## Quick Reference

### URLs

| Service | URL | Purpose |
|---------|-----|---------|
| Backend | `http://localhost:8000` | REST/GraphQL API |
| GraphQL Playground | `http://localhost:8000/graphql` | Query testing |
| Database | `localhost:5432` | PostgreSQL |

### Important Paths

```
Frontend:  C:\Users\Admin\my_app
Backend:   C:\Users\Admin\OneDrive\Desktop\my_app_backend
Database:  PostgreSQL (local or remote)
```

### Important Files

**Frontend:**
- `lib/src/core/api/api_service.dart` - API calls
- `lib/src/routes/app_routes.dart` - Routes
- `lib/src/core/storage/secure_storage.dart` - Token storage

**Backend:**
- `main.py` - FastAPI app setup
- `graphql_api/schema.py` - GraphQL schema
- `graphql_api/query.py` - GraphQL queries
- `graphql_api/mutation.py` - GraphQL mutations
- `database.py` - Database connection

---

## Additional Resources

- [Flutter Documentation](https://flutter.dev)
- [FastAPI Documentation](https://fastapi.tiangolo.com)
- [GraphQL Documentation](https://graphql.org)
- [PostgreSQL Documentation](https://www.postgresql.org/docs)
- [JWT Documentation](https://jwt.io)

---

**Full-Stack integration documentation complete!** 🚀

For frontend-only details, see: [PROJECT_DOCUMENTATION.md](../my_app/PROJECT_DOCUMENTATION.md)  
For backend-only details, see: [BACKEND_DOCUMENTATION.md](BACKEND_DOCUMENTATION.md)


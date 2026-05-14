# 📦 Dependencies & Architecture Documentation

## Semua Dependencies yang Digunakan

### Core Flutter & Dart

- `flutter: sdk` - Flutter framework
- `cupertino_icons: ^1.0.8` - iOS style icons

### Firebase Services

- `firebase_core: ^3.1.0` - Firebase initialization
- `firebase_auth: ^5.1.0` - User authentication
- `cloud_firestore: ^5.1.0` - Real-time database
- `firebase_storage: ^12.1.0` - File storage (untuk gambar)
- `firebase_messaging: ^15.1.0` - Push notifications (FCM)

### State Management

- `provider: ^6.2.1` - State management & dependency injection

### UI & Utilities

- `cached_network_image: ^3.4.1` - Image caching & loading
- `intl: ^0.19.0` - Internationalization & date formatting
- `uuid: ^4.0.0` - Generate unique IDs
- `flutter_lints: ^4.0.0` - Linting rules

---

## 🏗 Architecture Overview

### Design Pattern

```
┌─────────────────────────────────────────┐
│         UI Layer (Screens)              │
│  - LoginScreen, RegisterScreen          │
│  - DashboardScreen                      │
│  - NotificationDetailScreen             │
└──────────────────┬──────────────────────┘
                   │
┌──────────────────▼──────────────────────┐
│      Providers (State Management)       │
│  - AuthProvider                         │
│  - NotificationProvider                 │
└──────────────────┬──────────────────────┘
                   │
┌──────────────────▼──────────────────────┐
│      Services (Business Logic)          │
│  - AuthService                          │
│  - NotificationService                  │
│  - FcmService                           │
│  - FirebaseService                      │
└──────────────────┬──────────────────────┘
                   │
┌──────────────────▼──────────────────────┐
│      Models (Data Layer)                │
│  - UserModel                            │
│  - NotificationModel                    │
└──────────────────┬──────────────────────┘
                   │
┌──────────────────▼──────────────────────┐
│    External Services (Firebase)         │
│  - Firebase Auth                        │
│  - Firestore Database                   │
│  - Firebase Storage                     │
│  - Firebase Cloud Messaging             │
└─────────────────────────────────────────┘
```

### Data Flow

#### Login Flow

```
User Input
    ↓
LoginScreen → AuthProvider.login()
    ↓
AuthService.login()
    ↓
FirebaseAuth.signInWithEmailAndPassword()
    ↓
Save to Firestore (users collection)
    ↓
Update FCM Token
    ↓
Navigate to Dashboard
```

#### Notification Reception Flow

```
Firebase Cloud Messaging
    ↓
FcmService.onMessage / onMessageOpenedApp
    ↓
Extract notification data
    ↓
Save to Firestore (notifications collection)
    ↓
NotificationProvider.loadNotifications()
    ↓
StreamBuilder listen to Firestore
    ↓
DashboardScreen rebuild & display
```

---

## 📊 Database Collections Structure

### Users Collection

**Path:** `users/{uid}`

```json
{
  "uid": "string (user ID dari Firebase Auth)",
  "email": "string",
  "displayName": "string",
  "profileImageUrl": "string (optional)",
  "createdAt": "timestamp",
  "fcmToken": "string (untuk push notifications)"
}
```

**Indexes:**

- Primary: `uid`
- Secondary: `email` (unique)

### Notifications Collection

**Path:** `notifications/{docId}`

```json
{
  "id": "string (unique ID)",
  "userId": "string (reference ke users.uid)",
  "title": "string",
  "description": "string (optional)",
  "imageUrl": "string (optional, Firebase Storage URL)",
  "timestamp": "timestamp",
  "isRead": "boolean",
  "notificationType": "string (danger_detected, alert, info, etc)"
}
```

**Indexes:**

- Composite: `userId + timestamp`
- Composite: `userId + isRead + timestamp`

---

## 🔐 Authentication & Security

### Firebase Authentication

- **Type:** Email & Password
- **Session Management:** Firebase Auth automatically handle tokens
- **Token Refresh:** Automatic (handled by Firebase SDK)

### Firestore Security Rules (Test Mode)

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

### Firestore Security Rules (Production)

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read, write: if request.auth.uid == uid;
    }
    match /notifications/{docId} {
      allow read: if request.auth.uid == resource.data.userId;
      allow delete: if request.auth.uid == resource.data.userId;
    }
  }
}
```

---

## 🔄 State Management Implementation

### Provider Pattern

**AuthProvider:**

```dart
class AuthProvider extends ChangeNotifier {
  // State
  bool _isLoading = false;
  String? _errorMessage;
  UserModel? _currentUser;

  // Methods
  Future<bool> login(...) async {}
  Future<bool> register(...) async {}
  Future<void> logout() async {}

  // Streams
  Stream<bool> get authStateStream {}
}
```

**NotificationProvider:**

```dart
class NotificationProvider extends ChangeNotifier {
  // State
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  NotificationModel? _selectedNotification;

  // Methods
  Future<void> loadNotifications(String userId) async {}
  Stream<List<NotificationModel>> getNotificationsStream(...) {}
  Future<void> selectNotification(String id) async {}
}
```

### Why Provider?

- ✅ Simple & easy to understand
- ✅ Built-in dependency injection
- ✅ Lifecycle management
- ✅ Supports multiple providers
- ✅ Minimal boilerplate

---

## 📱 Push Notification Flow

### FCM Message Structure

```json
{
  "notification": {
    "title": "Deteksi Berbahaya",
    "body": "Ada aktivitas mencurigakan",
    "imageUrl": "https://..."
  },
  "data": {
    "notificationId": "notif-123",
    "userId": "user-uid",
    "notificationType": "danger_detected",
    "timestamp": "2024-12-06T10:30:00Z"
  },
  "token": "eC0q...xyz"
}
```

### Message Handling States

1. **Foreground** (App visible)
   - Catch via `FirebaseMessaging.onMessage`
   - Show dialog atau local notification
   - No auto-navigation

2. **Background** (App di background)
   - Catch via `FirebaseMessaging.onMessageOpenedApp`
   - User tap notification → trigger action
   - Usually navigate to detail screen

3. **Killed** (App tidak running)
   - Catch via `getInitialMessage()`
   - Check at startup
   - Navigate if pending notification

---

## 🎨 UI Component Structure

### Screen Hierarchy

```
MyApp (Material App)
├── MyAppHome (StreamBuilder - auth state)
│   ├── LoginScreen
│   │   ├── Email field
│   │   ├── Password field
│   │   └── Login button
│   ├── RegisterScreen
│   │   ├── Name field
│   │   ├── Email field
│   │   ├── Password fields
│   │   └── Register button
│   ├── DashboardScreen
│   │   ├── AppBar (with logout)
│   │   ├── NotificationCard (list)
│   │   └── FAB (create test notification)
│   └── NotificationDetailScreen
│       ├── Image (cached)
│       ├── Title & metadata
│       ├── Description
│       └── Action buttons
```

### Reusable Components

**NotificationCard:**

- Display notification in list
- Show image, title, timestamp
- Unread indicator
- Tap to open detail

**CustomTextField:**

- Can be extracted to separate widget
- Supports prefix/suffix icons
- Validation support

---

## 🧪 Testing Strategy

### Unit Tests

```dart
// Test AuthService
test('Login should return true on success', () async {
  final service = AuthService();
  final result = await service.login(
    email: 'test@example.com',
    password: 'password123'
  );
  expect(result, true);
});
```

### Widget Tests

```dart
testWidgets('Login button should be enabled', (WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  expect(find.byType(ElevatedButton), findsWidgets);
});
```

### Integration Tests

```dart
// Test full flow: Register → Login → View notifications
```

### Manual Testing Checklist

- [ ] Register account
- [ ] Login dengan credentials
- [ ] Logout
- [ ] Create test notification
- [ ] View notification list
- [ ] Open notification detail
- [ ] Mark as read
- [ ] Delete notification
- [ ] Receive real push notification
- [ ] App handle notification when in background

---

## 🚀 Performance Optimization

### 1. Image Caching

```dart
CachedNetworkImage(
  imageUrl: url,
  placeholder: CircularProgressIndicator(),
  cacheManager: CustomCacheManager.instance,
)
```

### 2. Lazy Loading

```dart
ListView.builder(
  itemCount: notifications.length,
  itemBuilder: (context, index) => NotificationCard(),
)
```

### 3. Stream Optimization

```dart
// Only rebuild when data actually changes
notifProvider.notificationsStream(userId)
  // Firebase automatically optimizes subscription
```

### 4. Memory Management

```dart
@override
void dispose() {
  _controller.dispose();
  _subscription?.cancel();
  super.dispose();
}
```

---

## 📈 Scalability Considerations

### Current Limitations

- Single device per user (FCM token)
- No pagination implemented
- No offline support

### Improvements untuk Production

1. **Multi-device support**
   - Store multiple FCM tokens per user
   - Send ke semua devices

2. **Pagination**
   - Implement in DashboardScreen
   - Load more notifications on scroll

3. **Offline Support**
   - Enable Firestore offline persistence
   - Sync saat online kembali

4. **Caching**
   - Local database (Hive/SQLite)
   - Reduce Firestore reads

5. **Search & Filter**
   - Implement search in notification list
   - Filter by type, date, read status

---

## 🔍 Debugging Tools

### Firebase Console

- Monitoring real-time usage
- Check authentication logs
- View Firestore queries
- Monitor FCM delivery

### Flutter DevTools

```bash
flutter pub global activate devtools
flutter pub global run devtools
```

### Android Studio / VS Code

- Breakpoints
- Variable inspection
- Step through code

### Logging Best Practices

```dart
// Use consistent logging
print('✅ Success: message');      // Success
print('❌ Error: message');        // Error
print('🔄 Info: message');        // Info
print('⚠️ Warning: message');    // Warning
```

---

## 📚 File Structure Summary

```
lib/
├── main.dart (97 lines)
├── core/
│   ├── app_routes.dart (25 lines)
│   └── app_constants.dart (25 lines)
├── models/
│   ├── user_model.dart (60 lines)
│   └── notification_model.dart (100 lines)
├── services/
│   ├── firebase_service.dart (40 lines)
│   ├── firebase_options.dart (40 lines)
│   ├── auth_service.dart (140 lines)
│   ├── fcm_service.dart (85 lines)
│   └── notification_service.dart (120 lines)
├── providers/
│   ├── auth_provider.dart (110 lines)
│   └── notification_provider.dart (105 lines)
└── screens/
    ├── auth/
    │   ├── login_screen.dart (210 lines)
    │   └── register_screen.dart (250 lines)
    ├── home/
    │   └── dashboard_screen.dart (230 lines)
    └── notification/
        └── notification_detail_screen.dart (200 lines)

Total: ~1,700 lines of code
```

---

## 🎓 Learning Resources

### Flutter

- [Flutter Official Documentation](https://flutter.dev/docs)
- [Flutter Cookbook](https://flutter.dev/docs/cookbook)
- [Provider Package](https://pub.dev/packages/provider)

### Firebase

- [Firebase for Flutter](https://firebase.flutter.dev/)
- [Firebase Realtime Database vs Firestore](https://firebase.google.com/docs/database/rtdb-vs-firestore)
- [FCM Documentation](https://firebase.google.com/docs/cloud-messaging)

### Dart

- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Null Safety](https://dart.dev/null-safety)
- [Async & Await](https://dart.dev/guides/language/language-tour#async-await)

---

## ⚡ Quick Reference

### Common Commands

```bash
# Install dependencies
flutter pub get

# Run application
flutter run

# Build release APK
flutter build apk --release

# Clean build
flutter clean

# Format code
dart format lib/

# Analyze code
dart analyze lib/

# Get dependencies tree
flutter pub deps
```

### Useful Keyboard Shortcuts

- `R` - Hot reload (in terminal)
- `Q` - Quit (in terminal)
- `P` - Toggle performance overlay
- `L` - Toggle debug logging
- `D` - Detach from running app

---

## 📞 Support & Troubleshooting

Jika ada issues, cek:

1. [README.md](README.md) - General setup & features
2. [FIREBASE_SETUP.md](FIREBASE_SETUP.md) - Firebase configuration
3. [INTEGRATION_GUIDE.md](INTEGRATION_GUIDE.md) - Backend integration
4. Console logs untuk error messages
5. Firebase Console untuk debugging

# 🚀 Mobile Skripsi - Detection Alert System

Aplikasi Flutter untuk sistem notifikasi push menggunakan Firebase Authentication, Cloud Messaging, dan Firestore database.

## ✨ Fitur Utama

### 🔐 Autentikasi

- Login dengan Email & Password menggunakan Firebase Authentication
- Registrasi user baru dengan validasi form
- Logout & session management
- Null safety implementation

### 📱 Push Notifications

- Firebase Cloud Messaging (FCM) integration
- Receive push notifications di foreground, background, dan saat app di-kill
- Automatic FCM token management & refresh
- Local database sync dengan Firestore

### 🔔 Notification Management

- List semua notifikasi user
- Real-time sync dengan Firestore menggunakan Streams
- Mark notification as read
- Delete notification
- Detail view dengan gambar & metadata

### 🎨 UI/UX

- Material Design 3
- Gradient backgrounds
- Cached network image loading
- Responsive layout
- Dark mode ready

---

## 📁 Struktur Project

```
lib/
├── main.dart                           # Entry point aplikasi
├── core/
│   ├── app_routes.dart                # Route management
│   └── app_constants.dart             # Constants & strings
├── models/
│   ├── user_model.dart                # User data model
│   └── notification_model.dart        # Notification data model
├── services/
│   ├── firebase_service.dart          # Firebase initialization
│   ├── auth_service.dart              # Authentication logic
│   ├── fcm_service.dart               # FCM setup & handlers
│   ├── notification_service.dart      # Notification CRUD
│   └── firebase_options.dart          # Firebase credentials
├── providers/
│   ├── auth_provider.dart             # Auth state management
│   └── notification_provider.dart     # Notification state management
└── screens/
    ├── auth/
    │   ├── login_screen.dart          # Login UI
    │   └── register_screen.dart       # Registration UI
    ├── home/
    │   └── dashboard_screen.dart      # Notification list UI
    └── notification/
        └── notification_detail_screen.dart  # Detail view UI
```

---

## 🛠 Tech Stack

### Framework & Language

- **Flutter 3.24.1** - Mobile framework
- **Dart 3.5.1** - Programming language
- **null-safety** - Type safety

### Firebase Services

- **firebase_core** - Firebase initialization
- **firebase_auth** - User authentication
- **cloud_firestore** - Real-time database
- **firebase_storage** - File storage
- **firebase_messaging** - Push notifications

### State Management

- **provider** - State management pattern

### UI & Utilities

- **cached_network_image** - Image caching
- **intl** - Date/time formatting
- **uuid** - Unique ID generation
- **cupertino_icons** - iOS icons

---

## 🚀 Cara Menjalankan

### Prerequisites

```bash
# Pastikan Flutter sudah terinstall
flutter --version

# Upgrade Flutter (optional)
flutter upgrade
```

### Setup & Run

1. **Install dependencies**

   ```bash
   cd d:\app_mobileskripsi\mobile_skripsi
   flutter pub get
   ```

2. **Configure Firebase** (IMPORTANT!)
   - Follow [FIREBASE_SETUP.md](FIREBASE_SETUP.md) untuk setup Firebase
   - Download google-services.json & GoogleService-Info.plist
   - Update firebase_options.dart dengan credentials

3. **Run aplikasi**

   ```bash
   # Run di emulator/device
   flutter run

   # Run dengan mode release
   flutter run --release

   # Run dengan specific device
   flutter run -d <device-id>
   ```

4. **Build APK** (Android)

   ```bash
   flutter build apk --release
   # Output: build/app/outputs/flutter-apk/app-release.apk
   ```

5. **Build IPA** (iOS)
   ```bash
   flutter build ios --release
   ```

---

## 📚 Penjelasan Kode

### 1. main.dart - Entry Point

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase sebelum runApp
  await FirebaseService().initialize();

  // Inisialisasi FCM
  await FcmService().initialize();

  runApp(const MyApp());
}
```

**Penjelasan:**

- `WidgetsFlutterBinding.ensureInitialized()` - Memastikan Flutter framework siap
- `FirebaseService().initialize()` - Menginisialisasi Firebase SDK
- `FcmService().initialize()` - Setup push notification listeners
- `MultiProvider` - Inject AuthProvider & NotificationProvider ke semua widgets

### 2. auth_service.dart - Authentication Logic

```dart
// Login dengan email & password
Future<bool> login({
  required String email,
  required String password,
}) async {
  final userCredential = await _firebaseService.auth
      .signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

  // Save user data ke Firestore
  await _saveUserToFirestore(...);
  return true;
}
```

**Penjelasan:**

- Menggunakan Firebase Authentication untuk verify email/password
- Auto-sync user data ke Firestore
- Error handling dengan try-catch

### 3. fcm_service.dart - Push Notifications

```dart
// Listen notifikasi saat app di foreground
FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

// Listen saat notifikasi di-tap (app di background)
FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);

// Get initial message jika app di-kill
final initialMessage = await _firebaseMessaging.getInitialMessage();
```

**Penjelasan:**

- Handle 3 state: foreground, background, dan killed
- Automatic token refresh tracking
- Token disimpan ke Firestore untuk targeting notifications

### 4. auth_provider.dart - State Management

```dart
class AuthProvider extends ChangeNotifier {
  Future<bool> login({...}) async {
    _isLoading = true;
    notifyListeners(); // Notify UI bahwa state berubah

    try {
      final result = await _authService.login(...);
      return result;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

**Penjelasan:**

- `ChangeNotifier` - Untuk notify UI tentang perubahan state
- `_isLoading` - Loading state untuk UI
- `_errorMessage` - Error message untuk display
- `authStateStream` - Real-time auth state monitoring

### 5. notification_model.dart - Data Model

```dart
class NotificationModel {
  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'],
      userId: map['userId'],
      title: map['title'],
      imageUrl: map['imageUrl'],
      timestamp: DateTime.parse(map['timestamp']),
      isRead: map['isRead'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      // ... other fields
    };
  }
}
```

**Penjelasan:**

- `fromMap()` - Convert Firestore document ke object (deserialization)
- `toMap()` - Convert object ke Firestore document (serialization)
- `copyWith()` - Create modified copy (immutability pattern)

### 6. dashboard_screen.dart - UI & Streams

```dart
StreamBuilder(
  stream: notifProvider.getNotificationsStream(userId),
  builder: (context, snapshot) {
    final notifications = snapshot.data ?? [];
    return ListView.builder(
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        return NotificationCard(notifications[index]);
      },
    );
  },
)
```

**Penjelasan:**

- `StreamBuilder` - Listen real-time updates dari Firestore
- Auto-rebuild ketika ada data baru
- Handle loading & error states
- Null-safe dengan `?? []`

---

## 🔄 Flow Aplikasi

### Login Flow

```
LoginScreen
  → input email & password
  → AuthProvider.login()
  → FirebaseAuth.signInWithEmailAndPassword()
  → Save user data ke Firestore
  → Update FCM token
  → Navigate ke Dashboard
```

### Notification Flow

```
Backend/FCM → Send push notification
  → FcmService.onMessageOpenedApp
  → Extract notification data
  → Save ke Firestore
  → StreamBuilder update
  → DashboardScreen refresh
  → User tap → NotificationDetailScreen
```

### Real-time Update

```
Firestore Database
  → NotificationService.notificationsStream()
  → StreamBuilder listen
  → UI auto-rebuild ketika ada changes
```

---

## 💾 Database Schema

### Users Collection

```json
{
  "uid": "user123",
  "email": "user@example.com",
  "displayName": "John Doe",
  "profileImageUrl": "https://...",
  "createdAt": "2024-12-06T10:30:00Z",
  "fcmToken": "eC0q...xyz"
}
```

### Notifications Collection

```json
{
  "id": "notif-123",
  "userId": "user123",
  "title": "Deteksi Berbahaya",
  "description": "Ada aktivitas mencurigakan terdeteksi",
  "imageUrl": "https://storage.firebase.../image.jpg",
  "timestamp": "2024-12-06T10:30:00Z",
  "isRead": false,
  "notificationType": "danger_detected"
}
```

---

## 🧪 Testing

### Unit Test (optional setup)

```bash
flutter test
```

### Manual Testing Checklist

- [ ] Login dengan email & password valid
- [ ] Register user baru
- [ ] Logout
- [ ] Receive push notification di foreground
- [ ] Receive push notification di background
- [ ] Tap notification → navigate ke detail
- [ ] Mark notification as read
- [ ] Delete notification
- [ ] Real-time sync (open 2 devices & send notification)

---

## 🔐 Security Notes

### Development Mode

- Firestore di-set ke test mode (allow semua read/write)
- Firebase rules perlu di-update untuk production

### Production Setup

Ganti Firestore rules dengan:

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

## 🐛 Common Issues & Solutions

| Issue                     | Solution                                                      |
| ------------------------- | ------------------------------------------------------------- |
| Firebase not initialized  | Check main.dart - pastikan await initialization               |
| FCM token null            | Clear cache: `flutter clean && flutter pub get`               |
| Notifikasi tidak diterima | Pastikan FCM token tersimpan di Firestore                     |
| Login error               | Pastikan firebase_options.dart sudah updated                  |
| Firestore empty           | Pastikan rules di-set ke test mode atau update security rules |

---

## 📞 Support

Untuk lebih lanjut tentang Firebase setup, lihat:

- [FIREBASE_SETUP.md](FIREBASE_SETUP.md)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Flutter Firebase Plugin](https://firebase.flutter.dev/)

---

## 📝 License

Project ini untuk keperluan skripsi. Silakan gunakan & modifikasi sesuai kebutuhan.

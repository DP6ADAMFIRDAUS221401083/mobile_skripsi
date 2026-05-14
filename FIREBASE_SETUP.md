# 🔥 Firebase Setup & Configuration Guide

Panduan lengkap untuk setup Firebase di Flutter Mobile Skripsi application.

## 📋 Daftar Isi

1. [Setup Firebase Project](#setup-firebase-project)
2. [Konfigurasi Android](#konfigurasi-android)
3. [Konfigurasi iOS](#konfigurasi-ios)
4. [Setup FCM](#setup-fcm)
5. [Testing & Debugging](#testing--debugging)

---

## 1. Setup Firebase Project

### Langkah 1: Buat Firebase Project

1. Buka [Firebase Console](https://console.firebase.google.com/)
2. Klik "Add Project"
3. Masukkan nama project: `mobile-skripsi` (atau nama lain sesuai pilihan)
4. Pilih lokasi region
5. Klik "Create Project"

### Langkah 2: Setup Authentication (Email & Password)

1. Di Firebase Console, buka **Authentication** → **Sign-in method**
2. Enable **Email/Password**
3. Klik **Save**

### Langkah 3: Setup Firestore Database

1. Di Firebase Console, buka **Firestore Database**
2. Klik **Create Database**
3. Pilih region: **asia-southeast1** (atau sesuai lokasi)
4. Pilih mode: **Start in test mode** (untuk development)
   - ⚠️ PENTING: Ganti dengan production rules sebelum production!
5. Klik **Create**

### Langkah 4: Setup Cloud Storage

1. Di Firebase Console, buka **Storage**
2. Klik **Get Started**
3. Pilih region yang sama dengan Firestore
4. Klik **Done**

---

## 2. Konfigurasi Android

### Langkah 1: Download google-services.json

1. Di Firebase Console, klik settings project ⚙️
2. Buka tab **Service Accounts**
3. Di bawah "Firebase Admin SDK", klik **Generate New Private Key**
   - Atau klik **Add App** → Android
4. Download **google-services.json**

### Langkah 2: Letakkan File di Project

```
android/app/google-services.json
```

### Langkah 3: Update android/build.gradle

```gradle
// Project-level build.gradle
buildscript {
    dependencies {
        // Add this line
        classpath 'com.google.gms:google-services:4.3.15'
    }
}
```

### Langkah 4: Update android/app/build.gradle

```gradle
// App-level build.gradle
plugins {
    // Add this
    id 'com.google.gms.google-services'
}
```

### Langkah 5: Update android/app/AndroidManifest.xml

```xml
<!-- Tambahkan permissions ini -->
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

<!-- Untuk FCM, tambahkan di dalam <application> -->
<service
    android:name=".MainActivity"
    android:exported="false" />
```

---

## 3. Konfigurasi iOS

### Langkah 1: Download GoogleService-Info.plist

1. Di Firebase Console, klik **Add App** → **iOS**
2. Masukkan Bundle ID: `com.example.mobileSkripsi`
3. Download **GoogleService-Info.plist**

### Langkah 2: Tambahkan ke Xcode Project

1. Buka `ios/Runner.xcworkspace` (bukan .xcodeproj)
2. Drag & drop **GoogleService-Info.plist** ke Xcode
3. Pastikan checklist di "Copy items if needed" ✓
4. Pilih target: **Runner** ✓

### Langkah 3: Update ios/Podfile

```ruby
# Uncomment platform line
platform :ios, '11.0'

# Tambahkan FCM pod
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= [
        '$(inherited)',
        'PERMISSION_NOTIFICATIONS=1',
      ]
    end
  end
end
```

### Langkah 4: Update ios/Runner/Info.plist

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Need access to photos for notifications</string>

<key>UIBackgroundModes</key>
<array>
    <string>fetch</string>
    <string>remote-notification</string>
</array>
```

---

## 4. Setup FCM (Firebase Cloud Messaging)

### Langkah 1: Enable FCM di Firebase Console

1. Buka Firebase Console
2. Di **Cloud Messaging** tab
3. Klik **Edit API Permissions**
4. Enable "Cloud Messaging API"

### Langkah 2: Get Server Key (untuk send notification dari backend)

1. Firebase Console → Project Settings ⚙️
2. Tab **Cloud Messaging**
3. Copy **Server API Key** (untuk backend integration)

### Langkah 3: Update lib/services/firebase_options.dart

Replace dengan credentials dari Firebase:

```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'AIzaSyD...', // Dari google-services.json - apiKey
  appId: '1:123...', // Dari google-services.json - appId
  messagingSenderId: '123...', // Dari google-services.json - sender_id
  projectId: 'mobile-skripsi', // Project ID
  storageBucket: 'mobile-skripsi.appspot.com',
);
```

### Langkah 4: Get FCM Token (untuk testing)

Run aplikasi di emulator/device:

```bash
cd d:\app_mobileskripsi\mobile_skripsi
flutter run
```

Lihat console output untuk FCM Token:

```
✅ FCM Token: eC0q...xyz (ini FCM token Anda)
```

---

## 5. Testing & Debugging

### Test Login Lokal

1. Login Screen
2. Gunakan email & password untuk test:
   ```
   Email: test@example.com
   Password: test123456
   ```

### Send Test Notification (dari Firebase Console)

1. Firebase Console → **Cloud Messaging**
2. Klik **Send your first message**
3. Isi:
   - Title: "Deteksi Berbahaya"
   - Body: "Ada aktivitas mencurigakan terdeteksi"
4. Pilih **Send to topics** atau **Send to token**
5. Target device FCM token
6. Klik **Send**

### Send Test Notification (dari Firestore)

Buat document di Firestore:

```json
{
  "id": "doc-id-123",
  "userId": "user-uid-here",
  "title": "Deteksi Berbahaya",
  "description": "Ada aktivitas mencurigakan di area X",
  "imageUrl": "https://example.com/image.jpg",
  "timestamp": "2024-12-06T10:30:00Z",
  "isRead": false,
  "notificationType": "danger_detected"
}
```

### Debugging Console Output

Buka terminal dan lihat logs:

```bash
# Android
flutter logs

# iOS
flutter logs

# Filter Firebase logs
flutter logs | grep -i firebase
```

---

## 📝 Firestore Database Structure

```
users/ (collection)
├── {uid}/ (document)
│   ├── uid: string
│   ├── email: string
│   ├── displayName: string
│   ├── profileImageUrl: string (optional)
│   ├── createdAt: timestamp
│   └── fcmToken: string

notifications/ (collection)
├── {docId}/ (document)
│   ├── id: string
│   ├── userId: string (reference to users)
│   ├── title: string
│   ├── description: string (optional)
│   ├── imageUrl: string (optional, URL or path to Firebase Storage)
│   ├── timestamp: timestamp
│   ├── isRead: boolean
│   └── notificationType: string ('danger_detected', 'alert', 'info', etc)
```

### Firestore Security Rules (Production)

Ganti test mode rules dengan:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users dapat read/write data mereka sendiri
    match /users/{uid} {
      allow read, write: if request.auth.uid == uid;
    }

    // Users dapat read notifikasi mereka
    match /notifications/{docId} {
      allow read: if request.auth.uid == resource.data.userId;
      allow delete: if request.auth.uid == resource.data.userId;
    }
  }
}
```

---

## 🐛 Troubleshooting

### Error: "Failed to initialize Firebase"

- Pastikan google-services.json / GoogleService-Info.plist sudah ditambahkan
- Cek Firebase Console - pastikan project sudah dibuat

### Error: "No credentials provided"

- Pastikan sudah login dengan akun Google di Firebase Console
- Refresh credentials di project settings

### FCM Token null

- Pastikan permissions sudah di-grant di device
- Cek AndroidManifest.xml & Info.plist
- Clear app cache dan reinstall

### Notifikasi tidak diterima

- Pastikan FCM token sudah tersimpan di Firestore
- Cek notification payload format di backend
- Pastikan app tidak di-force stop

---

## ✅ Checklist Setup Sebelum Production

- [ ] google-services.json ditambahkan ke android/app/
- [ ] GoogleService-Info.plist ditambahkan ke iOS project
- [ ] firebase_options.dart diupdate dengan credentials
- [ ] Firestore Security Rules di-update (test mode → production)
- [ ] FCM Server Key dikonfigurasi di backend
- [ ] Push notification permissions enabled di Android & iOS
- [ ] Test login berhasil
- [ ] Test notifikasi push berhasil diterima
- [ ] Error handling sudah proper di semua screens

---

## 📞 Referensi

- [Firebase Flutter Setup](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)
- [FCM Documentation](https://firebase.google.com/docs/cloud-messaging)
- [Firestore Rules](https://firebase.google.com/docs/firestore/security/overview)

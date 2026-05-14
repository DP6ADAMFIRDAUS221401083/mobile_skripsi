import 'package:firebase_messaging/firebase_messaging.dart';
import 'auth_service.dart';

/// Service untuk setup Firebase Cloud Messaging (FCM)
class FcmService {
  static final FcmService _instance = FcmService._internal();

  factory FcmService() {
    return _instance;
  }

  FcmService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final AuthService _authService = AuthService();

  /// Initialize FCM
  Future<void> initialize() async {
    try {
      // Request permission dari user (untuk iOS)
      NotificationSettings settings =
          await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      print('User granted permission: ${settings.authorizationStatus}');

      // Get FCM token
      final token = await _firebaseMessaging.getToken();
      print('✅ FCM Token: $token');

      // Simpan FCM token ke Firestore
      if (_authService.currentUser != null && token != null) {
        await _authService.updateFcmToken(
          _authService.currentUser!.uid,
          token,
        );
      }

      // Refresh token ketika berubah
      _firebaseMessaging.onTokenRefresh.listen((newToken) async {
        print('🔄 FCM Token refreshed: $newToken');
        if (_authService.currentUser != null) {
          await _authService.updateFcmToken(
            _authService.currentUser!.uid,
            newToken,
          );
        }
      });

      // Handle notifikasi ketika app di foreground
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle notifikasi ketika app di background & di-tap
      FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);

      // Handle initial message ketika app di-kill
      final initialMessage =
          await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        _handleBackgroundMessage(initialMessage);
      }

      print('✅ FCM initialized successfully');
    } catch (e) {
      print('❌ FCM initialization error: $e');
    }
  }

  /// Handle notifikasi ketika app di foreground
  void _handleForegroundMessage(RemoteMessage message) {
    print('=== Foreground Message ===');
    print('Title: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
    print('Data: ${message.data}');

    // Bisa trigger local notification atau update UI di sini
    // Pada contoh ini kita bisa update provider untuk show notification
  }

  /// Handle notifikasi ketika di-tap (app di background atau di-kill)
  Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    print('=== Background Message ===');
    print('Title: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
    print('Data: ${message.data}');

    // Handle navigation atau action ketika user tap notifikasi
    // Ini akan di-handle di level app (routing)
  }

  /// Get current FCM token
  Future<String?> getToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      print('❌ Get FCM token error: $e');
      return null;
    }
  }
}

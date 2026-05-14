import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';
import 'firebase_service.dart';

/// Service untuk menangani notifikasi
class NotificationService {
  static final NotificationService _instance =
      NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FirebaseService _firebaseService = FirebaseService();

  /// Get all notifikasi untuk user
  Future<List<NotificationModel>> getNotifications(String userId) async {
    try {
      final querySnapshot = await _firebaseService.firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get();

      final notifications = querySnapshot.docs
          .map((doc) =>
              NotificationModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      return notifications;
    } catch (e) {
      print('❌ Get notifications error: $e');
      return [];
    }
  }

  /// Stream notifikasi real-time
  Stream<List<NotificationModel>> notificationsStream(String userId) {
    return _firebaseService.firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((querySnapshot) {
      return querySnapshot.docs
          .map((doc) =>
              NotificationModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  /// Get single notifikasi by ID
  Future<NotificationModel?> getNotificationById(String notificationId) async {
    try {
      final doc = await _firebaseService.firestore
          .collection('notifications')
          .doc(notificationId)
          .get();

      if (doc.exists) {
        return NotificationModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('❌ Get notification by ID error: $e');
      return null;
    }
  }

  /// Mark notifikasi sebagai read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _firebaseService.firestore
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true});
      print('✅ Notification marked as read');
    } catch (e) {
      print('❌ Mark as read error: $e');
    }
  }

  /// Create notifikasi (untuk testing/admin)
  Future<String> createNotification({
    required String userId,
    required String title,
    String? description,
    String? imageUrl,
    String? notificationType,
  }) async {
    try {
      final notification = NotificationModel(
        id: _firebaseService.firestore.collection('notifications').doc().id,
        userId: userId,
        title: title,
        description: description,
        imageUrl: imageUrl,
        timestamp: DateTime.now(),
        isRead: false,
        notificationType: notificationType,
      );

      final docRef = await _firebaseService.firestore
          .collection('notifications')
          .add(notification.toMap());

      print('✅ Notification created: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Create notification error: $e');
      rethrow;
    }
  }

  /// Delete notifikasi
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firebaseService.firestore
          .collection('notifications')
          .doc(notificationId)
          .delete();
      print('✅ Notification deleted');
    } catch (e) {
      print('❌ Delete notification error: $e');
    }
  }
}

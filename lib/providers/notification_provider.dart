import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../models/notification_model.dart';

/// Provider untuk menangani notifikasi
class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _errorMessage;
  NotificationModel? _selectedNotification;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  NotificationModel? get selectedNotification => _selectedNotification;

  /// Load notifikasi untuk user
  Future<void> loadNotifications(String userId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _notifications = await _notificationService.getNotifications(userId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Get real-time stream notifikasi
  Stream<List<NotificationModel>> getNotificationsStream(String userId) {
    return _notificationService.notificationsStream(userId);
  }

  /// Select notifikasi untuk dilihat detailnya
  Future<void> selectNotification(String notificationId) async {
    try {
      _selectedNotification =
          await _notificationService.getNotificationById(notificationId);

      // Mark as read
      if (_selectedNotification != null) {
        await _notificationService.markAsRead(notificationId);

        // Update isRead status di list
        final index = _notifications.indexWhere((n) => n.id == notificationId);
        if (index != -1) {
          _notifications[index] = _notifications[index].copyWith(isRead: true);
        }
      }

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Create notifikasi (untuk testing)
  Future<void> createNotification({
    required String userId,
    required String title,
    String? description,
    String? imageUrl,
    String? notificationType,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _notificationService.createNotification(
        userId: userId,
        title: title,
        description: description,
        imageUrl: imageUrl,
        notificationType: notificationType,
      );

      // Reload notifikasi
      // userId sudah diketahui dari context atau parameter
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Delete notifikasi
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _notificationService.deleteNotification(notificationId);
      _notifications.removeWhere((n) => n.id == notificationId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear selected notification
  void clearSelectedNotification() {
    _selectedNotification = null;
    notifyListeners();
  }
}

/// Model untuk Notifikasi
class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final String? imageUrl;
  final DateTime timestamp;
  final bool isRead;
  final String? notificationType; // 'danger_detected', 'alert', dll

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.imageUrl,
    required this.timestamp,
    this.isRead = false,
    this.notificationType,
  });

  /// Convert dari Map (Firestore) ke NotificationModel
  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String?,
      imageUrl: map['imageUrl'] as String?,
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'] as String)
          : DateTime.now(),
      isRead: map['isRead'] as bool? ?? false,
      notificationType: map['notificationType'] as String?,
    );
  }

  /// Convert dari NotificationModel ke Map (untuk Firestore)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'notificationType': notificationType,
    };
  }

  /// Copy dengan beberapa field baru
  NotificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? imageUrl,
    DateTime? timestamp,
    bool? isRead,
    String? notificationType,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      notificationType: notificationType ?? this.notificationType,
    );
  }
}

/// Model untuk User
class UserModel {
  final String uid;
  final String email;
  final String? displayName;
  final String? profileImageUrl;
  final DateTime createdAt;
  final String? fcmToken;

  UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.profileImageUrl,
    required this.createdAt,
    this.fcmToken,
  });

  /// Convert dari Map (Firestore) ke UserModel
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String? ?? '',
      email: map['email'] as String? ?? '',
      displayName: map['displayName'] as String?,
      profileImageUrl: map['profileImageUrl'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      fcmToken: map['fcmToken'] as String?,
    );
  }

  /// Convert dari UserModel ke Map (untuk Firestore)
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt.toIso8601String(),
      'fcmToken': fcmToken,
    };
  }
}

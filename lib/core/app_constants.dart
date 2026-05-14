/// App constants
class AppConstants {
  // App Info
  static const String appName = 'Detection Alert';
  static const String appVersion = '1.0.0';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String notificationsCollection = 'notifications';

  // Notification Types
  static const String notificationTypeDanger = 'danger_detected';
  static const String notificationTypeAlert = 'alert';
  static const String notificationTypeInfo = 'info';

  // Error Messages
  static const String errorLoginFailed = 'Login failed. Please try again.';
  static const String errorRegisterFailed =
      'Registration failed. Please try again.';
  static const String errorUnexpected = 'An unexpected error occurred.';

  // Success Messages
  static const String successLoginSuccess = 'Login successful!';
  static const String successRegisterSuccess = 'Registration successful!';
  static const String successLogoutSuccess = 'Logged out successfully!';

  // Validation Messages
  static const String validationEmailRequired = 'Email is required';
  static const String validationPasswordRequired = 'Password is required';
  static const String validationPasswordMinLength =
      'Password must be at least 6 characters';
}

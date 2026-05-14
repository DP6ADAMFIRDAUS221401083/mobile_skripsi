import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/firebase_service.dart';
import 'services/fcm_service.dart';
import 'providers/auth_provider.dart';
import 'providers/notification_provider.dart';
import 'core/app_routes.dart';
import 'core/app_constants.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await FirebaseService().initialize();

  // Initialize FCM
  await FcmService().initialize();

  runApp(const MyApp());
}

/// Main App Widget
class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Auth Provider
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),
        // Notification Provider
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        debugShowCheckedModeBanner: false,
        home: const MyAppHome(),
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}

/// Home Widget - untuk handle navigation based on auth state
class MyAppHome extends StatelessWidget {
  const MyAppHome({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // Listen ke auth state stream
        return StreamBuilder<bool>(
          stream: authProvider.authStateStream,
          builder: (context, snapshot) {
            // Jika ada koneksi dan user sudah authenticated
            if (snapshot.connectionState == ConnectionState.active) {
              final isAuthenticated = snapshot.data ?? false;

              if (isAuthenticated) {
                return const DashboardScreen();
              } else {
                return const LoginScreen();
              }
            }

            // Loading state
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          },
        );
      },
    );
  }
}

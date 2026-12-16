import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/firebase_options.dart';
import 'config/environment.dart';
import 'pages/welcome_page.dart';
import 'pages/sign_in_page.dart';
import 'pages/sign_up_page.dart';
import 'pages/main_nav_page.dart';
import 'pages/owner_main_nav_page.dart';
import 'pages/admin_login_page.dart';
import 'pages/admin_dashboard_page.dart';
import 'pages/password_recovery_page.dart';
import 'pages/owner_pending_approval_page.dart';
import 'models/user_role.dart';
import 'utils/web_session.dart';
import 'widgets/mobile_frame.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env file
  await AppEnvironment.init();

  // Validate required environment variables
  if (!AppEnvironment.validateRequired()) {
    throw Exception('Missing required environment variables. Check .env file.');
  }

  // Firebase — Auth + Firestore
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Supabase — used exclusively for image storage (shop gallery, logos,
  // best-seller item photos). Not used for auth or any database data;
  // Firebase Auth + Firestore remain the source of truth for everything
  // except image files.
  await Supabase.initialize(
    url: AppEnvironment.supabaseUrl,
    publishableKey: AppEnvironment.supabaseAnonKey,
  );

  // Website: a page refresh keeps you on your home screen if you're
  // still signed in. Phones always start on Welcome, as before.
  final role = await resumedWebRole();
  final startRoute = switch (role) {
    UserRole.customer => '/home',
    UserRole.owner => '/owner',
    UserRole.admin => '/admin-dashboard',
    null => '/welcome',
  };

  runApp(MyApp(initialRoute: startRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, this.initialRoute = '/welcome'});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kafelo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFA67C5B),
        ),
        useMaterial3: true,
      ),
      builder: (context, child) => MobileFrame(child: child ?? const SizedBox.shrink()),
      initialRoute: initialRoute,
      routes: {
        '/welcome': (context) => const WelcomePage(),
        '/signin': (context) => const SignInPage(),
        '/signup': (context) => const SignUpPage(),
        '/home': (context) => const MainNavPage(),
        '/owner': (context) => const OwnerMainNavPage(),
        '/admin-login': (context) => const AdminLoginPage(),
        '/admin-dashboard': (context) => const AdminDashboardPage(),
        '/password-recovery': (context) => const PasswordRecoveryPage(),
        '/owner-pending': (context) => const OwnerPendingApprovalPage(),
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screen/user/splash_screen.dart';
import 'screen/user/login_screen.dart';
import 'screen/user/onboarding_screen.dart';
import 'screen/user/signup_screen.dart';
import 'screen/user/forgot_password_screen.dart';
import 'screen/home_screen.dart';
import 'models/complaint_model.dart';
import 'screen/admin/admin_dashboard.dart';
import 'screen/admin/complaint_detail_page.dart';
import 'screen/super/super_main_wrapper.dart';
import 'screen/user/auth_service.dart' show AppSession, UserRole, UserSession, AuthService;
import 'utils/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const CollegeApp());
}

class CollegeApp extends StatelessWidget {
  const CollegeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'College Suggestion Box',
      theme: ThemeData(primarySwatch: Colors.red),
      routes: {
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.onboarding: (context) => const OnboardingScreen(),
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.signup: (context) => const SignupScreen(),
        AppRoutes.forgotPassword: (context) => const ForgotPasswordScreen(),
        AppRoutes.home: (context) => HomeScreen(session: AppSession.current),
        AppRoutes.adminDashboard: (context) => const AdminDashboard(),
        AppRoutes.superAdminDashboard: (context) => const SuperMainWrapper(),
        AppRoutes.complaintDetail: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is Complaint) {
            return ComplaintDetailPage(complaint: args);
          }
          return const Scaffold(
            body: Center(child: Text('Complaint not found')),
          );
        },
      },
      home: const RootRouter(),
    );
  }
}

class RootRouter extends StatelessWidget {
  const RootRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserSession?>(
      stream: AuthService().sessionChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        final session = snapshot.data;
        if (session != null) {
          switch (session.role) {
            case UserRole.student:
              return HomeScreen(session: session);
            case UserRole.admin:
              return const AdminDashboard();
            case UserRole.superAdmin:
              return const SuperMainWrapper();
          }
        }

        return const SplashScreen();
      },
    );
  }
}

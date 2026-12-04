import 'package:flutter/material.dart';
import 'package:codebase_app/domain/data/models/news_model.dart';
import 'package:codebase_app/ui/screen/screen.dart';
import 'package:codebase_app/modules/content/news/presentation/screens/news_detail_screen.dart';
import 'package:codebase_app/modules/content/news/presentation/screens/news_list_screen.dart';
import 'package:page_transition/page_transition.dart';
import 'package:codebase_app/modules/content/discovery/presentation/screens/discovery_screen.dart';
import 'package:codebase_app/modules/content/knowledge/presentation/screens/knowledge_screen.dart';
import 'package:codebase_app/modules/content/discovery/presentation/screens/quick_action_screen.dart';
import 'package:codebase_app/ui/screen/test/fcm_test_screen.dart';
import 'package:codebase_app/features/home/presentation/main_shell.dart';
import 'package:codebase_app/features/splash/presentation/splash_screen.dart';
import 'package:codebase_app/features/auth/presentation/screens/signin_screen.dart';
import 'package:codebase_app/features/auth/presentation/screens/signup_screen.dart';
import 'package:codebase_app/features/auth/presentation/screens/forgot_password_screen.dart';

/// Legacy named routes (modules / settings). Prefer [AppRoutes] + go_router for auth/home.
class Routes {
  Routes._();

  static const String splashScreen = "/splashScreen";
  static const String loginScreen = "/loginScreen";
  static const String signupScreen = "/signupScreen";
  static const String mainScreen = "/mainScreen";
  static const String settingScreen = "/settingScreen";
  static const String newsListScreen = "/newsListScreen";
  static const String newsDetailScreen = "/newsDetailScreen";
  static const String forgotPasswordScreen = "/forgotPasswordScreen";
  static const String fcmTestScreen = "/fcmTestScreen";
  static const String searchScreen = "/searchScreen";
  static const String privacySecurityScreen = "/privacySecurityScreen";
  static const String supportCenterScreen = "/supportCenterScreen";
  static const String aboutAppScreen = "/aboutAppScreen";
  static const String feedbackScreen = "/feedbackScreen";
  static const String profileScreen = "/profileScreen";
  static const String updateProfileScreen = "/updateProfileScreen";
  static const String tipListScreen = "/tipListScreen";
  static const String tipDetailScreen = "/tipDetailScreen";
  static const String knowledgeListScreen = "/knowledgeListScreen";
  static const String discoveryScreen = "/discoveryScreen";
  static const String quickActionScreen = "/quickActionScreen";

  static String initScreen() => splashScreen;

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case mainScreen:
        return PageTransition(
          child: const MainShell(),
          type: PageTransitionType.rightToLeft,
          duration: const Duration(milliseconds: 350),
          reverseDuration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      case splashScreen:
        return PageTransition(
          duration: const Duration(milliseconds: 350),
          reverseDuration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: const SplashScreen(),
          type: PageTransitionType.fade,
        );
      case loginScreen:
        return PageTransition(
          child: const SignInScreen(),
          type: PageTransitionType.rightToLeft,
          duration: const Duration(milliseconds: 350),
          reverseDuration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      case signupScreen:
        return PageTransition(
          child: const SignUpScreen(),
          type: PageTransitionType.rightToLeft,
          duration: const Duration(milliseconds: 350),
          reverseDuration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      case settingScreen:
        return PageTransition(
          child: const SettingScreen(),
          type: PageTransitionType.fade,
        );
      case newsListScreen:
        final args = settings.arguments as NewsListScreen?;
        return PageTransition(
          child: args ?? const NewsListScreen(),
          type: PageTransitionType.fade,
        );
      case newsDetailScreen:
        final args = settings.arguments as NewsModel;
        return PageTransition(
          child: NewsDetailScreen(news: args),
          type: PageTransitionType.fade,
        );
      case forgotPasswordScreen:
        return PageTransition(
          child: const ForgotPasswordScreen(),
          type: PageTransitionType.fade,
        );
      case fcmTestScreen:
        return PageTransition(
          child: const FCMTestScreen(),
          type: PageTransitionType.fade,
        );
      case searchScreen:
        return PageTransition(
          child: const SearchScreen(),
          type: PageTransitionType.fade,
        );
      case privacySecurityScreen:
        return PageTransition(
          child: const PrivacySecurityScreen(),
          type: PageTransitionType.fade,
        );
      case supportCenterScreen:
        return PageTransition(
          child: const SupportCenterScreen(),
          type: PageTransitionType.fade,
        );
      case aboutAppScreen:
        return PageTransition(
          child: const AboutAppScreen(),
          type: PageTransitionType.fade,
        );
      case feedbackScreen:
        return PageTransition(
          child: const FeedbackScreen(),
          type: PageTransitionType.fade,
        );
      case profileScreen:
        return PageTransition(
          child: const ProfileScreen(),
          type: PageTransitionType.fade,
        );
      case updateProfileScreen:
        return PageTransition(
          child: const UpdateProfileScreen(),
          type: PageTransitionType.fade,
        );
      case tipListScreen:
        return PageTransition(
          child: const TipScreen(),
          type: PageTransitionType.fade,
        );
      case tipDetailScreen:
        final args = settings.arguments as String;
        return PageTransition(
          child: TipDetailScreen(tipId: args),
          type: PageTransitionType.fade,
        );
      case knowledgeListScreen:
        return PageTransition(
          child: const KnowledgeScreen(),
          type: PageTransitionType.fade,
        );
      case discoveryScreen:
        return PageTransition(
          child: const DiscoveryScreen(),
          type: PageTransitionType.fade,
        );
      case quickActionScreen:
        final args = settings.arguments as Map<String, String>;
        return PageTransition(
          child: QuickActionScreen(
            actionType: args['actionType']!,
            title: args['title']!,
          ),
          type: PageTransitionType.fade,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Route not found')),
          ),
        );
    }
  }
}

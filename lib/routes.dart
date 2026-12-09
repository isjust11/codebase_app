import 'package:codebase_app/app/router/app_router.dart';

/// Deprecated aliases for [AppRoutes]. Prefer go_router + [AppRoutes] directly.
@Deprecated('Use AppRoutes with context.push / context.go')
class Routes {
  Routes._();

  static const String splashScreen = AppRoutes.splash;
  static const String loginScreen = AppRoutes.login;
  static const String signupScreen = AppRoutes.signup;
  static const String mainScreen = AppRoutes.home;
  static const String settingScreen = AppRoutes.settings;
  static const String newsListScreen = AppRoutes.newsList;
  static const String newsDetailScreen = AppRoutes.newsDetail;
  static const String forgotPasswordScreen = AppRoutes.forgotPassword;
  static const String fcmTestScreen = AppRoutes.fcmTest;
  static const String searchScreen = AppRoutes.search;
  static const String privacySecurityScreen = AppRoutes.privacySecurity;
  static const String supportCenterScreen = AppRoutes.supportCenter;
  static const String aboutAppScreen = AppRoutes.aboutApp;
  static const String feedbackScreen = AppRoutes.feedback;
  static const String profileScreen = AppRoutes.profile;
  static const String updateProfileScreen = AppRoutes.updateProfile;
  static const String tipListScreen = AppRoutes.tipList;
  static const String tipDetailScreen = AppRoutes.tipDetail;
  static const String knowledgeListScreen = AppRoutes.knowledgeList;
  static const String discoveryScreen = AppRoutes.discovery;
  static const String quickActionScreen = AppRoutes.quickAction;
  static const String inviteHomeScreen = AppRoutes.inviteHome;
  static const String inviteCatalogScreen = AppRoutes.inviteCatalog;
  static const String inviteEditorScreen = AppRoutes.inviteEditor;

  static String initScreen() => splashScreen;
}

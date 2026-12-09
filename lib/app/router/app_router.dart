import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:codebase_app/core/navigation/navigation_service.dart';
import 'package:codebase_app/domain/data/models/news_model.dart';
import 'package:codebase_app/features/auth/presentation/screens/signin_screen.dart';
import 'package:codebase_app/features/auth/presentation/screens/signup_screen.dart';
import 'package:codebase_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:codebase_app/features/splash/presentation/splash_screen.dart';
import 'package:codebase_app/features/home/presentation/main_shell.dart';
import 'package:codebase_app/features/dev_gallery/presentation/ui_gallery_screen.dart';
import 'package:codebase_app/features/invite/presentation/invite_home_screen.dart';
import 'package:codebase_app/features/invite/presentation/screens/invite_catalog_screen.dart';
import 'package:codebase_app/features/invite/presentation/screens/invite_editor_screen.dart';
import 'package:codebase_app/features/invite/presentation/screens/invite_guests_screen.dart';
import 'package:codebase_app/features/invite/presentation/screens/invite_preview_screen.dart';
import 'package:codebase_app/modules/content/news/presentation/screens/news_detail_screen.dart';
import 'package:codebase_app/modules/content/news/presentation/screens/news_list_screen.dart';
import 'package:codebase_app/modules/content/discovery/presentation/screens/discovery_screen.dart';
import 'package:codebase_app/modules/content/discovery/presentation/screens/quick_action_screen.dart';
import 'package:codebase_app/modules/content/knowledge/presentation/screens/knowledge_screen.dart';
import 'package:codebase_app/modules/content/tip/presentation/screens/tip_screen.dart';
import 'package:codebase_app/modules/content/tip/presentation/screens/tip_detail_screen.dart';
import 'package:codebase_app/modules/content/search/presentation/screens/search_screen.dart';
import 'package:codebase_app/ui/screen/setting/settings_screen.dart';
import 'package:codebase_app/ui/screen/setting/page/pravicy_security_screen.dart';
import 'package:codebase_app/ui/screen/setting/page/support_center_screen.dart';
import 'package:codebase_app/ui/screen/setting/page/about_app_screen.dart';
import 'package:codebase_app/ui/screen/setting/page/feedback_screen.dart';
import 'package:codebase_app/ui/screen/profile/profile_screen.dart';
import 'package:codebase_app/ui/screen/profile/update_profile_screen.dart';
import 'package:codebase_app/ui/screen/test/fcm_test_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const settings = '/settings';
  static const newsList = '/news';
  static const newsDetail = '/news/detail';
  static const search = '/search';
  static const privacySecurity = '/privacy-security';
  static const supportCenter = '/support-center';
  static const aboutApp = '/about';
  static const feedback = '/feedback';
  static const profile = '/profile';
  static const updateProfile = '/profile/update';
  static const tipList = '/tips';
  static const tipDetail = '/tips/detail';
  static const knowledgeList = '/knowledge';
  static const discovery = '/discovery';
  static const quickAction = '/discovery/quick-action';
  static const fcmTest = '/fcm-test';
  static const inviteHome = '/invite';
  static const inviteCatalog = '/invite/templates';
  static const invitePreview = '/invite/preview';
  static const inviteEditor = '/invite/events/:id';
  static const inviteGuests = '/invite/events/:id/guests';
  static const devGallery = '/dev';

  static String inviteEditorPath(String id) =>
      '/invite/events/${Uri.encodeComponent(id)}';

  static String inviteGuestsPath(String id) =>
      '/invite/events/${Uri.encodeComponent(id)}/guests';
}

enum _AppTransition { fade, slideRight, none }

CustomTransitionPage<void> _page(
  GoRouterState state,
  Widget child, {
  _AppTransition transition = _AppTransition.fade,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 350),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      switch (transition) {
        case _AppTransition.none:
          return child;
        case _AppTransition.fade:
          return FadeTransition(opacity: curved, child: child);
        case _AppTransition.slideRight:
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(curved),
            child: FadeTransition(opacity: curved, child: child),
          );
      }
    },
  );
}

GoRoute _fadeRoute(String path, WidgetBuilder builder) {
  return GoRoute(
    path: path,
    pageBuilder: (context, state) =>
        _page(state, builder(context), transition: _AppTransition.fade),
  );
}

GoRoute _slideRoute(String path, WidgetBuilder builder) {
  return GoRoute(
    path: path,
    pageBuilder: (context, state) =>
        _page(state, builder(context), transition: _AppTransition.slideRight),
  );
}

GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: NavigationService.instance.navigatorKey,
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) =>
            _page(state, const SplashScreen(), transition: _AppTransition.fade),
      ),
      _slideRoute(AppRoutes.login, (_) => const SignInScreen()),
      _slideRoute(AppRoutes.signup, (_) => const SignUpScreen()),
      _slideRoute(
        AppRoutes.forgotPassword,
        (_) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) =>
            _page(state, const MainShell(), transition: _AppTransition.fade),
      ),
      _fadeRoute(AppRoutes.settings, (_) => const SettingScreen()),
      _fadeRoute(AppRoutes.newsList, (_) => const NewsListScreen()),
      GoRoute(
        path: AppRoutes.newsDetail,
        pageBuilder: (context, state) {
          final news = state.extra;
          final child = news is NewsModel
              ? NewsDetailScreen(news: news)
              : const Scaffold(body: Center(child: Text('Missing news')));
          return _page(state, child, transition: _AppTransition.slideRight);
        },
      ),
      _fadeRoute(AppRoutes.search, (_) => const SearchScreen()),
      _fadeRoute(
        AppRoutes.privacySecurity,
        (_) => const PrivacySecurityScreen(),
      ),
      _fadeRoute(AppRoutes.supportCenter, (_) => const SupportCenterScreen()),
      _fadeRoute(AppRoutes.aboutApp, (_) => const AboutAppScreen()),
      _fadeRoute(AppRoutes.feedback, (_) => const FeedbackScreen()),
      _fadeRoute(AppRoutes.profile, (_) => const ProfileScreen()),
      _fadeRoute(AppRoutes.updateProfile, (_) => const UpdateProfileScreen()),
      _fadeRoute(AppRoutes.tipList, (_) => const TipScreen()),
      GoRoute(
        path: AppRoutes.tipDetail,
        pageBuilder: (context, state) {
          final tipId = state.extra is String
              ? state.extra as String
              : state.uri.queryParameters['id'];
          final child = (tipId == null || tipId.isEmpty)
              ? const Scaffold(body: Center(child: Text('Missing tip')))
              : TipDetailScreen(tipId: tipId);
          return _page(state, child, transition: _AppTransition.slideRight);
        },
      ),
      _fadeRoute(AppRoutes.knowledgeList, (_) => const KnowledgeScreen()),
      _fadeRoute(AppRoutes.discovery, (_) => const DiscoveryScreen()),
      GoRoute(
        path: AppRoutes.quickAction,
        pageBuilder: (context, state) {
          final args = state.extra;
          final Widget child;
          if (args is Map) {
            child = QuickActionScreen(
              actionType: args['actionType']?.toString() ?? '',
              title: args['title']?.toString() ?? '',
            );
          } else {
            child = const Scaffold(body: Center(child: Text('Missing action')));
          }
          return _page(state, child, transition: _AppTransition.slideRight);
        },
      ),
      _fadeRoute(AppRoutes.fcmTest, (_) => const FCMTestScreen()),
      _fadeRoute(AppRoutes.inviteHome, (_) => const InviteHomeScreen()),
      _fadeRoute(AppRoutes.inviteCatalog, (_) => const InviteCatalogScreen()),
      GoRoute(
        path: AppRoutes.invitePreview,
        pageBuilder: (context, state) {
          final extra = state.extra;
          final child = extra is InvitePreviewArgs
              ? InvitePreviewScreen(args: extra)
              : const Scaffold(
                  body: Center(child: Text('Missing preview args')),
                );
          return _page(state, child, transition: _AppTransition.slideRight);
        },
      ),
      GoRoute(
        path: AppRoutes.inviteEditor,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final child = id.isEmpty
              ? const Scaffold(body: Center(child: Text('Missing event')))
              : InviteEditorScreen(eventId: Uri.decodeComponent(id));
          return _page(state, child, transition: _AppTransition.slideRight);
        },
      ),
      GoRoute(
        path: AppRoutes.inviteGuests,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final extra = state.extra;
          final title = extra is Map ? extra['title']?.toString() : null;
          final child = id.isEmpty
              ? const Scaffold(body: Center(child: Text('Missing event')))
              : InviteGuestsScreen(
                  eventId: Uri.decodeComponent(id),
                  eventTitle: title,
                );
          return _page(state, child, transition: _AppTransition.slideRight);
        },
      ),
      if (kDebugMode)
        _fadeRoute(AppRoutes.devGallery, (_) => const UiGalleryScreen()),
    ],
  );
}

extension GoRouterAuthNav on BuildContext {
  void goLogin() => go(AppRoutes.login);
  void goHome() => go(AppRoutes.home);

  void pushNewsDetail(NewsModel news) =>
      push(AppRoutes.newsDetail, extra: news);

  void pushTipDetail(String tipId) => push(AppRoutes.tipDetail, extra: tipId);

  void pushInviteEditor(String eventId) =>
      push(AppRoutes.inviteEditorPath(eventId));

  void pushQuickAction({required String actionType, required String title}) =>
      push(
        AppRoutes.quickAction,
        extra: {'actionType': actionType, 'title': title},
      );
}

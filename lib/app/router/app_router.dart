import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:codebase_app/core/navigation/navigation_service.dart';
import 'package:codebase_app/features/auth/presentation/screens/signin_screen.dart';
import 'package:codebase_app/features/auth/presentation/screens/signup_screen.dart';
import 'package:codebase_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:codebase_app/features/splash/presentation/splash_screen.dart';
import 'package:codebase_app/features/home/presentation/main_shell.dart';
import 'package:codebase_app/features/dev_gallery/presentation/ui_gallery_screen.dart';
import 'package:codebase_app/routes.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const devGallery = '/dev';
}

GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: NavigationService.instance.navigatorKey,
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const MainShell(),
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.devGallery,
          builder: (context, state) => const UiGalleryScreen(),
        ),
      // Bridge legacy Routes.* names used by Navigator.pushNamed
      GoRoute(
        path: '/splashScreen',
        redirect: (_, __) => AppRoutes.splash,
      ),
      GoRoute(
        path: '/loginScreen',
        redirect: (_, __) => AppRoutes.login,
      ),
      GoRoute(
        path: '/signupScreen',
        redirect: (_, __) => AppRoutes.signup,
      ),
      GoRoute(
        path: '/forgotPasswordScreen',
        redirect: (_, __) => AppRoutes.forgotPassword,
      ),
      GoRoute(
        path: '/mainScreen',
        redirect: (_, __) => AppRoutes.home,
      ),
      GoRoute(
        path: '/:legacy',
        builder: (context, state) {
          final name = '/${state.pathParameters['legacy']}';
          final route = Routes.generateRoute(
            RouteSettings(name: name, arguments: state.extra),
          );
          return _LegacyHost(route: route);
        },
      ),
    ],
  );
}

class _LegacyHost extends StatelessWidget {
  final Route<dynamic> route;
  const _LegacyHost({required this.route});

  @override
  Widget build(BuildContext context) {
    return Navigator(onGenerateRoute: (_) => route);
  }
}

extension GoRouterAuthNav on BuildContext {
  void goLogin() => go(AppRoutes.login);
  void goHome() => go(AppRoutes.home);
}

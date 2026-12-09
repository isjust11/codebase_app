import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:codebase_app/app/router/app_router.dart';
import 'package:codebase_app/gen/i18n/locales/app_localizations.dart';
import 'package:codebase_app/core/widgets/custom_dialog.dart';

class NavigationService {
  NavigationService._internal();

  static final NavigationService instance = NavigationService._internal();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  BuildContext? get _context => navigatorKey.currentContext;

  void go(String location) {
    final ctx = _context;
    if (ctx == null) return;
    GoRouter.of(ctx).go(location);
  }

  void push(String location, {Object? extra}) {
    final ctx = _context;
    if (ctx == null) return;
    GoRouter.of(ctx).push(location, extra: extra);
  }

  void pushReplacement(String location) {
    go(location);
  }

  void popToRootView() {
    final ctx = _context;
    if (ctx == null) return;
    final router = GoRouter.of(ctx);
    while (router.canPop()) {
      router.pop();
    }
  }

  void pop() {
    final ctx = _context;
    if (ctx == null) return;
    GoRouter.of(ctx).pop();
  }

  void popWithParam(param) {
    final ctx = _context;
    if (ctx == null) return;
    GoRouter.of(ctx).pop(param);
  }

  void showDialogTokenExpired() {
    final context = _context;
    if (context == null) return;
    final localizations = AppLocalizations.of(context);
    final message = localizations?.tokenExpiredMessage;
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext dialogContext) => CustomDialog(
        content: message,
        titleSubmit: 'OK',
        onSubmit: () {
          go(AppRoutes.login);
        },
      ),
    );
  }
}

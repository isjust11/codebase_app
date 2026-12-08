import 'package:flutter/material.dart';
import 'package:codebase_app/core/theme/app_color_tokens.dart';

/// Platform taken from [ThemeData.platform], so a widget follows the app theme
/// without a platform argument.
class BasePlatform {
  const BasePlatform._();

  static TargetPlatform of(BuildContext context) => Theme.of(context).platform;

  static bool isCupertino(BuildContext context) {
    final platform = of(context);
    return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
  }

  static bool isMaterial(BuildContext context) => !isCupertino(context);
}

/// Stateless widget that renders a Material or Cupertino body from the theme.
abstract class BasePlatformWidget extends StatelessWidget {
  const BasePlatformWidget({super.key});

  bool isCupertinoOf(BuildContext context) => BasePlatform.isCupertino(context);

  /// Color tokens from the parent [ThemeData]. Call inside build methods.
  AppColorTokens tokensOf(BuildContext context) => AppColorTokens.of(context);

  Widget buildAndroid(BuildContext context);

  Widget buildIos(BuildContext context);

  @override
  Widget build(BuildContext context) {
    return isCupertinoOf(context) ? buildIos(context) : buildAndroid(context);
  }
}

/// State base for widgets that branch on the current platform.
abstract class BasePlatformState<T extends StatefulWidget> extends State<T> {
  TargetPlatform get platform => BasePlatform.of(context);

  bool get isCupertino => BasePlatform.isCupertino(context);

  bool get isMaterial => !isCupertino;

  /// Color tokens from the parent [ThemeData]. Safe after [initState].
  AppColorTokens get tokens => AppColorTokens.of(context);

  /// Android / other Material platforms. Used when [build] is not overridden.
  Widget buildAndroid(BuildContext context) => const SizedBox.shrink();

  /// iOS and macOS. Falls back to [buildAndroid] when not overridden.
  Widget buildIos(BuildContext context) => buildAndroid(context);

  @override
  Widget build(BuildContext context) {
    return isCupertino ? buildIos(context) : buildAndroid(context);
  }
}

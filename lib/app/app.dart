import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scale_size/scale_size.dart';
import 'package:codebase_app/app/router/app_router.dart';
import 'package:codebase_app/blocs/language_cubit.dart';
import 'package:codebase_app/blocs/theme_cubit.dart';
import 'package:codebase_app/core/theme/app_themes.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final GoRouter _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, String>(
      builder: (context, languageState) {
        ScaleSize.init(context, designWidth: 360, designHeight: 640);
        return BlocBuilder<ThemeCubit, AppThemeState>(
          builder: (context, themeState) {
            return MaterialApp.router(
              key: ValueKey(
                '${languageState}_${themeState.mode}_${themeState.brand}',
              ),
              debugShowCheckedModeBanner: false,
              routerConfig: _router,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              locale: Locale(languageState),
              supportedLocales: AppLocalizations.delegate.supportedLocales,
              localeResolutionCallback: _localeCallback,
              theme: AppThemes.build(
                mode: themeState.mode,
                brand: themeState.brand,
              ),
              builder: (context, child) {
                final content = child ?? const SizedBox.shrink();
                if (!kDebugMode) return content;
                return Stack(
                  children: [
                    content,
                    _DevGalleryButton(router: _router),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Locale _localeCallback(Locale? locale, Iterable<Locale> supportedLocales) {
    if (locale == null) return supportedLocales.first;
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return supportedLocale;
      }
    }
    return supportedLocales.first;
  }
}

class _DevGalleryButton extends StatelessWidget {
  final GoRouter router;
  const _DevGalleryButton({required this.router});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) {
        final path = router.routerDelegate.currentConfiguration.uri.path;
        if (path == AppRoutes.devGallery) return const SizedBox.shrink();
        return Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 16, bottom: 28),
            child: FloatingActionButton.small(
              heroTag: 'dev-ui-gallery',
              backgroundColor: const Color(0xFF390077),
              foregroundColor: Colors.white,
              onPressed: () => router.push(AppRoutes.devGallery),
              child: const Icon(Icons.palette_outlined),
            ),
          ),
        );
      },
    );
  }
}

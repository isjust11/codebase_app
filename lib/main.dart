import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:codebase_app/app/app.dart';
import 'package:codebase_app/app/di/injection.dart';
import 'package:codebase_app/blocs/feedback_cubit.dart';
import 'package:codebase_app/blocs/fcm_cubit.dart';
import 'package:codebase_app/blocs/language_cubit.dart';
import 'package:codebase_app/blocs/media_cubit.dart';
import 'package:codebase_app/blocs/page_cubit.dart';
import 'package:codebase_app/blocs/theme_cubit.dart';
import 'package:codebase_app/blocs/user_interaction_cubit.dart';
import 'package:codebase_app/domain/repositories/fcm_repository.dart';
import 'package:codebase_app/domain/repositories/repositories.dart';
import 'package:codebase_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:codebase_app/modules/content/category/presentation/category_cubit.dart';
import 'package:codebase_app/core/storage/shared_preference.dart';
import 'package:codebase_app/services/fcm_service.dart';
import 'package:codebase_app/firebase_options.dart';

late FCMService fcmService;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await configureDependencies();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  fcmService = FCMService(fcmRepository: getIt.get<FcmRepository>());
  await fcmService.initialize();

  final language = await SharedPreferenceUtil.getCurrentLanguage();
  final theme = await SharedPreferenceUtil.getCurrentTheme();
  final brand = await SharedPreferenceUtil.getCurrentBrand();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LanguageCubit(language)),
        BlocProvider(create: (_) => ThemeCubit(mode: theme, brand: brand)),
        BlocProvider(
          create: (_) => AuthCubit(repository: getIt.get<AuthRepository>()),
        ),
        BlocProvider(
          create: (_) =>
              CategoryCubit(repository: getIt.get<CategoryRepository>()),
        ),
        BlocProvider(
          create: (_) => PageCubit(repository: getIt.get<PageRepository>()),
        ),
        BlocProvider(
          create: (_) =>
              FeedbackCubit(repository: getIt.get<FeedbackRepository>()),
        ),
        BlocProvider(
          create: (_) => MediaCubit(repository: getIt.get<MediaRepository>()),
        ),
        BlocProvider(
          create: (_) => UserInteractionCubit(
            repository: getIt.get<UserInteractionRepository>(),
          ),
        ),
        BlocProvider(
          create: (_) => FcmCubit(repository: getIt.get<FcmRepository>()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

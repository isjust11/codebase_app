import 'package:codebase_app/modules/content/search/presentation/bloc/search.dart';
import 'package:codebase_app/core/network/network.dart';
import 'package:codebase_app/domain/data/datasources/datasource.dart';
import 'package:codebase_app/domain/data/datasources/remote/fcm_remote_data_source.dart';
import 'package:codebase_app/domain/repositories/fcm_repository.dart';
import 'package:codebase_app/domain/repositories/repositories.dart';
import 'package:codebase_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:codebase_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:codebase_app/features/invite/data/datasources/invite_remote_data_source.dart';
import 'package:codebase_app/features/invite/data/repositories/invite_repository.dart';
import 'package:codebase_app/features/invite/presentation/cubit/invite_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies({GetIt? instance}) async {
  final sl = instance ?? getIt;
  registerCore(sl);
  registerDataSources(sl);
  registerRepositories(sl);
  await registerSharedPreferences(sl);
  registerModuleBlocs(sl);
}

void registerCore(GetIt sl) {
  sl.registerLazySingleton(() => Network.instance());
}

Future<void> registerSharedPreferences(GetIt sl) async {
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
}

void registerDataSources(GetIt sl) {
  sl.registerLazySingleton(() => AuthRemoteDataSource(network: sl.get()));
  sl.registerLazySingleton(() => UserLocalDataSource());
  sl.registerLazySingleton(() => UserRemoteDataSource(network: sl.get()));
  sl.registerLazySingleton(() => NewsRemoteDataSource(network: sl.get()));
  sl.registerLazySingleton(() => CategoryRemoteDataSource(network: sl.get()));
  sl.registerLazySingleton(
    () => FolkMedicineRemoteDataSource(network: sl.get()),
  );
  sl.registerLazySingleton(() => HerbalRemoteDataSource(network: sl.get()));
  sl.registerLazySingleton(() => AuthorRemoteDataSource(network: sl.get()));
  sl.registerLazySingleton(() => PageRemoteDataSource(network: sl.get()));
  sl.registerLazySingleton(() => FeedbackRemoteDataSource(network: sl.get()));
  sl.registerLazySingleton(() => MediaRemoteDataSource(network: sl.get()));
  sl.registerLazySingleton(
    () => UserInteractionRemoteDataSource(network: sl.get()),
  );
  sl.registerLazySingleton(() => TipDataSource(network: sl.get()));
  sl.registerLazySingleton(() => FcmRemoteDataSource(network: sl.get()));
  sl.registerLazySingleton(() => InviteRemoteDataSource(network: sl.get()));
}

void registerRepositories(GetIt sl) {
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl.get(),
      localDataSource: sl.get(),
    ),
  );
  sl.registerLazySingleton(
    () => UserRepository(
      userLocalDataSource: sl.get(),
      userRemoteDataSource: sl.get(),
    ),
  );
  sl.registerLazySingleton(
    () => NewsRepository(remoteDataSource: sl.get()),
  );
  sl.registerLazySingleton(
    () => CategoryRepository(remoteDataSource: sl.get()),
  );
  sl.registerLazySingleton(
    () => FolkMedicineRepository(remoteDataSource: sl.get()),
  );
  sl.registerLazySingleton(
    () => HerbalRepository(remoteDataSource: sl.get()),
  );
  sl.registerLazySingleton(() => AuthorRepository(dataSource: sl.get()));
  sl.registerLazySingleton(
    () => PageRepository(pageRemoteDataSource: sl.get()),
  );
  sl.registerLazySingleton(
    () => FeedbackRepository(remoteDataSource: sl.get()),
  );
  sl.registerLazySingleton(
    () => MediaRepository(remoteDataSource: sl.get()),
  );
  sl.registerLazySingleton(
    () => UserInteractionRepository(remoteDataSource: sl.get()),
  );
  sl.registerLazySingleton(() => TipRepository(dataSource: sl.get()));
  sl.registerLazySingleton(
    () => FcmRepository(remoteDataSource: sl.get()),
  );
  sl.registerLazySingleton(
    () => InviteRepository(dataSource: sl.get()),
  );
}

void registerModuleBlocs(GetIt sl) {
  sl.registerLazySingleton(
    () => SearchBloc(
      newsRepository: sl.get(),
      herbalRepository: sl.get(),
      folkMedicineRepository: sl.get(),
      sharedPreferences: sl.get(),
    ),
  );
  sl.registerLazySingleton(
    () => InviteCubit(repository: sl.get()),
  );
}

import 'package:codebase_app/domain/data/datasources/local/user_local_data_source.dart';
import 'package:codebase_app/domain/data/models/user_model.dart';
import 'package:codebase_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:codebase_app/features/auth/data/models/auth_model.dart';
import 'package:codebase_app/features/auth/data/models/register_model.dart';
import 'package:codebase_app/features/auth/data/models/verify_pin_model.dart';
import 'package:codebase_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:codebase_app/core/storage/shared_preference.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final UserLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<AuthModel> login(Map<String, dynamic> param) async {
    final authModel = await remoteDataSource.login(param);
    await localDataSource.saveTokenInfo(authModel);
    await localDataSource.saveUserInfo(authModel.user!);
    return authModel;
  }

  @override
  Future<RegisterModel> register(Map<String, dynamic> param) async {
    return remoteDataSource.register(param);
  }

  @override
  Future<UserModel?> getProfile() => localDataSource.getUserInfo();

  @override
  Future<VerifyPINModel> verifyPin(Map<String, dynamic> param) =>
      remoteDataSource.verifyPin(param);

  @override
  Future<VerifyPINModel> resendPin(Map<String, dynamic> param) =>
      remoteDataSource.resendPin(param);

  @override
  Future<AuthModel> mobileSocialLogin(Map<String, dynamic> param) async {
    final authModel = await remoteDataSource.mobileSocialLogin(param);
    await localDataSource.saveTokenInfo(authModel);
    await localDataSource.saveUserInfo(authModel.user!);
    return authModel;
  }

  @override
  Future<UserModel> updateProfile(UserModel updatedUserModel) async {
    final param = <String, dynamic>{
      'fullName': updatedUserModel.fullName,
      'email': updatedUserModel.email,
      'picture': updatedUserModel.picture,
      'phoneNumber': updatedUserModel.phoneNumber,
      'address': updatedUserModel.address,
      'birthDate': updatedUserModel.birthDate,
      'facebookLink': updatedUserModel.facebookLink,
      'instagramLink': updatedUserModel.instagramLink,
      'twitterLink': updatedUserModel.twitterLink,
      'linkedinLink': updatedUserModel.linkedinLink,
    };
    final userModel = await remoteDataSource.updateProfile(param);
    await localDataSource.saveUserInfo(userModel);
    return userModel;
  }

  @override
  Future<void> logout() => SharedPreferenceUtil.clearData();
}

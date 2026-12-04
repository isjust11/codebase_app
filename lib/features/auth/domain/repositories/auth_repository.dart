import 'package:codebase_app/domain/data/models/user_model.dart';
import 'package:codebase_app/features/auth/data/models/auth_model.dart';
import 'package:codebase_app/features/auth/data/models/register_model.dart';
import 'package:codebase_app/features/auth/data/models/verify_pin_model.dart';

abstract class AuthRepository {
  Future<AuthModel> login(Map<String, dynamic> param);
  Future<RegisterModel> register(Map<String, dynamic> param);
  Future<UserModel?> getProfile();
  Future<VerifyPINModel> verifyPin(Map<String, dynamic> param);
  Future<VerifyPINModel> resendPin(Map<String, dynamic> param);
  Future<AuthModel> mobileSocialLogin(Map<String, dynamic> param);
  Future<UserModel> updateProfile(UserModel updatedUserModel);
  Future<void> logout();
}

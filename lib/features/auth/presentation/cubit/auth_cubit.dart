import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:codebase_app/blocs/utils.dart';
import 'package:codebase_app/domain/data/models/user_model.dart';
import 'package:codebase_app/domain/repositories/fcm_repository.dart';
import 'package:codebase_app/features/auth/data/models/auth_model.dart';
import 'package:codebase_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:codebase_app/features/auth/domain/usecases/get_profile_usecase.dart';
import 'package:codebase_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:codebase_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:codebase_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/app/di/injection.dart' as di;
import 'package:codebase_app/services/social_login_service.dart';
import 'package:codebase_app/services/biometric_auth_service.dart';
import 'package:codebase_app/services/fcm_service.dart';
import 'package:codebase_app/core/storage/shared_preference.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;
  late final LoginUseCase _loginUseCase;
  late final LogoutUseCase _logoutUseCase;
  late final GetProfileUseCase _getProfileUseCase;

  AuthCubit({required this.repository}) : super(const AuthInitial()) {
    _loginUseCase = LoginUseCase(repository);
    _logoutUseCase = LogoutUseCase(repository);
    _getProfileUseCase = GetProfileUseCase(repository);
  }

  Future doLogin({String? userName, String? password}) async {
    try {
      emit(const AuthLoading());
      final auth = await _loginUseCase(
        username: userName!,
        password: password!,
      );
      await BiometricAuthService.storeCredentials(userName, password);
      await _sendFCMTokenAfterLogin();
      emit(AuthAuthenticated(auth));
    } catch (e) {
      emit(AuthFailure(BlocUtils.getMessageError(e)));
    }
  }

  Future<void> _sendFCMTokenAfterLogin() async {
    try {
      final fcmService = FCMService(
        fcmRepository: di.getIt.get<FcmRepository>(),
      );
      await fcmService.sendTokenToServer();
    } catch (e) {
      print('Error sending FCM token after login: $e');
    }
  }

  Future doLogout() async {
    try {
      emit(const AuthLoading());
      await _logoutUseCase();
      emit(const AuthLoggedOut());
    } catch (e) {
      emit(AuthFailure(BlocUtils.getMessageError(e)));
    }
  }

  Future getProfile() async {
    try {
      emit(const AuthLoading());
      final profile = await _getProfileUseCase();
      emit(AuthProfileLoaded(profile));
    } catch (e) {
      emit(AuthFailure(BlocUtils.getMessageError(e)));
    }
  }

  Future doForgotPassword({String? userName}) async {
    try {
      emit(const AuthLoading());
      emit(const AuthInitial());
    } catch (e) {
      emit(AuthFailure(BlocUtils.getMessageError(e)));
    }
  }

  Future doRegister({
    String? fullName,
    String? email,
    String? phone,
    String? userName,
    String? password,
  }) async {
    try {
      emit(const AuthLoading());
      final result = await repository.register({
        "fullName": fullName,
        "email": email,
        "phone": phone,
        "username": userName,
        "password": password,
      });
      emit(AuthRegistered(result));
    } catch (e) {
      emit(AuthFailure(BlocUtils.getMessageError(e)));
    }
  }

  Future verifyPin({required String email, required String pin}) async {
    try {
      emit(const AuthLoading());
      final result = await repository.verifyPin({"email": email, "pin": pin});
      emit(AuthPinVerified(result));
    } catch (e) {
      emit(AuthFailure(BlocUtils.getMessageError(e)));
    }
  }

  Future resendPin({required String email}) async {
    try {
      emit(const AuthLoading());
      final result = await repository.resendPin({"email": email});
      emit(AuthPinResent(result));
    } catch (e) {
      emit(AuthFailure(BlocUtils.getMessageError(e)));
    }
  }

  Future doGoogleLogin() async {
    try {
      emit(const AuthLoading());
      final available =
          await SocialLoginService.isGooglePlayServicesAvailable();
      if (!available) {
        emit(AuthFailure(
          AppLocalizations.current.googlePlayServicesNotAvailable,
        ));
        return;
      }

      final socialData = await SocialLoginService.signInWithGoogle();
      if (socialData == null) {
        emit(AuthFailure(AppLocalizations.current.googleSignInFailed));
        return;
      }

      final authModel = await repository.mobileSocialLogin(socialData);
      await BiometricAuthService.storeSocialLoginInfo(socialData);
      await _sendFCMTokenAfterLogin();
      emit(AuthAuthenticated(authModel));
    } catch (e) {
      emit(AuthFailure(BlocUtils.getMessageError(e)));
    }
  }

  Future doFacebookLogin() async {
    try {
      emit(const AuthLoading());
      final socialData = await SocialLoginService.signInWithFacebook();
      if (socialData == null) {
        emit(const AuthInitial());
        return;
      }

      final authModel = await repository.mobileSocialLogin(socialData);
      await BiometricAuthService.storeSocialLoginInfo(socialData);
      await _sendFCMTokenAfterLogin();
      emit(AuthAuthenticated(authModel));
    } catch (e) {
      emit(AuthFailure(BlocUtils.getMessageError(e)));
    }
  }

  Future doMobileSocialLogin({
    required String platformId,
    required String email,
    required String fullName,
    required String platform,
    required String accessToken,
    String? picture,
  }) async {
    try {
      emit(const AuthLoading());
      final authModel = await repository.mobileSocialLogin({
        "platformId": platformId,
        "email": email,
        "fullName": fullName,
        "platform": platform,
        "picture": picture,
        "accessToken": accessToken,
      });
      await _sendFCMTokenAfterLogin();
      emit(AuthAuthenticated(authModel));
    } catch (e) {
      emit(AuthFailure(BlocUtils.getMessageError(e)));
    }
  }

  Future doBiometricLogin() async {
    try {
      emit(const AuthLoading());
      final result = await BiometricAuthService.loginWithBiometrics();
      if (result.isSuccess && result.data != null) {
        if (result.isSocialLogin) {
          final authModel =
              await repository.mobileSocialLogin(result.data!);
          await _sendFCMTokenAfterLogin();
          emit(AuthAuthenticated(authModel));
        } else {
          final credentials = result.data!;
          await doLogin(
            userName: credentials['username'],
            password: credentials['password'],
          );
        }
      } else {
        emit(AuthFailure(
          result.message ?? 'Đăng nhập sinh trắc học thất bại',
        ));
      }
    } catch (e) {
      emit(AuthFailure(BlocUtils.getMessageError(e)));
    }
  }

  Future toggleBiometric(
    bool enabled, {
    String? username,
    String? password,
  }) async {
    try {
      if (enabled) {
        final capability =
            await BiometricAuthService.checkBiometricCapability();
        if (capability != BiometricCapability.available) {
          String message;
          switch (capability) {
            case BiometricCapability.notSupported:
              message = 'Thiết bị không hỗ trợ sinh trắc học';
              break;
            case BiometricCapability.notEnrolled:
              message =
                  'Chưa thiết lập sinh trắc học. Vui lòng thiết lập trong Cài đặt thiết bị';
              break;
            case BiometricCapability.notAvailable:
              message = 'Sinh trắc học không khả dụng';
              break;
            default:
              message = 'Lỗi không xác định';
          }
          throw Exception(message);
        }

        final authResult =
            await BiometricAuthService.authenticateWithBiometrics(
          localizedReason: 'Xác thực để bật đăng nhập bằng sinh trắc học',
        );

        if (!authResult.isSuccess) {
          throw Exception(
            authResult.message ?? 'Xác thực sinh trắc học thất bại',
          );
        }

        if (username != null && password != null) {
          await BiometricAuthService.storeCredentials(username, password);
        }
        await BiometricAuthService.setBiometricEnabledInApp(true);
      } else {
        await BiometricAuthService.setBiometricEnabledInApp(false);
        await BiometricAuthService.clearAllStoredLoginInfo();
      }
    } catch (e) {
      throw Exception(BlocUtils.getMessageError(e));
    }
  }

  Future<bool> isBiometricEnabled() async {
    return BiometricAuthService.isBiometricEnabledInApp();
  }

  Future<BiometricCapability> checkBiometricCapability() async {
    return BiometricAuthService.checkBiometricCapability();
  }

  Future updateProfile({required UserModel userModel}) async {
    try {
      emit(const AuthLoading());
      final updated = await repository.updateProfile(userModel);
      await SharedPreferenceUtil.saveUserInfo(updated);
      emit(AuthProfileUpdated(updated));
    } catch (e) {
      emit(AuthFailure(BlocUtils.getMessageError(e)));
    }
  }
}

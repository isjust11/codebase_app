import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:local_auth/local_auth.dart';
import 'package:codebase_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:codebase_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:codebase_app/domain/repositories/repositories.dart';
import 'package:go_router/go_router.dart';
import 'package:codebase_app/app/router/app_router.dart';
import 'package:codebase_app/gen/assets.gen.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/injection_container.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/widget.dart';
import 'package:codebase_app/services/biometric_auth_service.dart';
import 'package:codebase_app/core/storage/shared_preference.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>(
      create: (_) => AuthCubit(repository: getIt.get<AuthRepository>()),
      child: SignInBody(),
    );
  }
}

class SignInBody extends StatefulWidget {
  const SignInBody({super.key});

  @override
  _SignInScreenState createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  final GlobalKey<TextFieldState> _usernameFieldKey =
      GlobalKey<TextFieldState>();
  final GlobalKey<TextFieldState> _passwordFieldKey =
      GlobalKey<TextFieldState>();
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;
  bool _rememberMe = false;
  BiometricType _biometricType = BiometricType.fingerprint;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _passwordController = TextEditingController();
    _getRememberPassword();
    _checkBiometricAvailability();
  }

  Future<void> _getRememberPassword() async {
    _rememberMe = await SharedPreferenceUtil.getRememberPassword();
    if (_rememberMe) {
      final credentials = await BiometricAuthService.getStoredCredentials();
      _usernameController.text = credentials?["username"] ?? "";
      _passwordController.text = credentials?["password"] ?? "";
    }
    setState(() {});
  }

  Future<void> _checkBiometricAvailability() async {
    final capability = await BiometricAuthService.checkBiometricCapability();
    final enabled = await BiometricAuthService.isBiometricEnabledInApp();
    final biometricType = await BiometricAuthService.getAvailableBiometrics();
    if (biometricType.isNotEmpty) {
      _biometricType = biometricType.first;
    }
    setState(() {
      _biometricAvailable = capability == BiometricCapability.available;
      _biometricEnabled = enabled;
    });
  }

  // Hàm validation cho username
  String? _validateUsername(String value) {
    if (value.isEmpty) {
      return AppLocalizations.current.pleaseEnterUsername;
    }
    if (value.length < 3) {
      return AppLocalizations.current.usernameMin;
    }
    if (value.length > 20) {
      return AppLocalizations.current.usernameMax;
    }
    // Kiểm tra ký tự đặc biệt không được phép
    if (!RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(value)) {
      return AppLocalizations.current.usernameSpecial;
    }
    return null;
  }

  // Hàm validation cho password
  String? _validatePassword(String value) {
    if (value.isEmpty) {
      return AppLocalizations.current.pleaseEnterPassword;
    }
    if (value.length < 6) {
      return AppLocalizations.current.passwordMin;
    }
    if (value.length > 20) {
      return AppLocalizations.current.passwordMax;
    }
    return null;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go(AppRoutes.home);
        } else if (state is AuthFailure) {
          BaseSnackBar.error(context, state.message);
        }
      },
      child: BaseScreen(
        stateWidget: CustomBlocResult<AuthCubit, AuthState>(
          loadingType: LoadingType.threeArchedCircle,
          loadingState: (state) => state is AuthLoading,
          message: AppLocalizations.current.loading,
          backgroundColor: Colors.black.withValues(alpha: 0.4),
          indicatorColor: AppColors.baseColor,
          size: AppDimens.size_32,
        ),
        messageNotify: const SizedBox.shrink(),
        hideAppBar: true,
        // title: AppLocalizations.current.appName,
        body: Container(
          decoration: BoxDecoration(color: AppColors.white),
          child: Form(
            key: _formKey,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.size_24),
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _buildLoginLabel(),
                      SizedBox(height: AppDimens.size_40),
                      BaseTextInput(
                        key: _usernameFieldKey,
                        prefixIcon: SvgPicture.asset(
                          Assets.icons.icEmail,
                          width: AppDimens.size_20,
                          height: AppDimens.size_20,
                          color: AppColors.textMediumGrey,
                        ),
                        textController: _usernameController,
                        obscureText: false,
                        hintText: AppLocalizations.current.userName,
                        fontWeight: FontWeight.w600,
                        fontSize: AppDimens.size_16,
                        validator: _validateUsername,
                        isRequired: true,
                        staggerIndex: 0,
                      ),
                      SizedBox(height: AppDimens.size_16),
                      BaseTextInput(
                        key: _passwordFieldKey,
                        prefixIcon: SvgPicture.asset(
                          Assets.icons.icLockPassword,
                          width: AppDimens.size_20,
                          height: AppDimens.size_20,
                          color: AppColors.textMediumGrey,
                        ),
                        textController: _passwordController,
                        obscureText: true,
                        hintText: AppLocalizations.current.password,
                        fontWeight: FontWeight.w600,
                        fontSize: AppDimens.size_16,
                        validator: _validatePassword,
                        isRequired: true,
                        staggerIndex: 1,
                      ),
                      const SizedBox(height: AppDimens.size_8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          BaseCheckbox(
                            value: _rememberMe,
                            label: AppLocalizations.current.rememberMe,
                            labelColor: AppColors.textMediumGrey,
                            staggerIndex: 2,
                            onChanged: (value) {
                              setState(() {
                                _rememberMe = value;
                                SharedPreferenceUtil.setRememberPassword(
                                  _rememberMe,
                                );
                              });
                            },
                          ),
                          InkWell(
                            onTap: () {
                              context.push(AppRoutes.forgotPassword);
                            },
                            child: BaseTextLabel(
                              AppLocalizations.current.forgotPassword,
                              fontSize: AppDimens.size_16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.baseColor,
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppDimens.size_8),
                      _biometricAvailable && _biometricEnabled
                          ? Row(
                              children: [
                                Expanded(child: _buildLoginButton()),
                                SizedBox(width: AppDimens.size_12),
                                _buildBiometricLoginButton(),
                              ],
                            )
                          : _buildLoginButton(),
                      SizedBox(height: AppDimens.size_16),
                      // Divider với text "hoặc"
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: AppColors.dividerGrey,
                              thickness: 1,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppDimens.size_16,
                            ),
                            child: BaseTextLabel(
                              AppLocalizations.current.or,
                              fontSize: AppDimens.size_14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMediumGrey,
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: AppColors.dividerGrey,
                              thickness: 1,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppDimens.size_16),

                      BaseButton(
                        type: BaseButtonType.outline,
                        height: AppDimens.size_48,
                        borderRadius: AppDimens.size_8,
                        backgroundColor: AppColors.white,
                        borderColor: AppColors.inputBorderLight,
                        foregroundColor: AppColors.textDark,
                        staggerIndex: 4,
                        onTap: () => context.read<AuthCubit>().doGoogleLogin(),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              Assets.icons.icGoogle,
                              width: AppDimens.size_20,
                              height: AppDimens.size_20,
                            ),
                            SizedBox(width: AppDimens.size_12),
                            BaseTextLabel(
                              AppLocalizations.current.loginWithGoogle,
                              fontSize: AppDimens.size_14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: AppDimens.size_12),
                      BaseButton(
                        type: BaseButtonType.primary,
                        height: AppDimens.size_48,
                        borderRadius: AppDimens.size_8,
                        backgroundColor: const Color(0xFF265DA4),
                        borderColor: const Color(0xFF06264D),
                        foregroundColor: AppColors.white,
                        staggerIndex: 5,
                        onTap: () =>
                            context.read<AuthCubit>().doFacebookLogin(),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              Assets.icons.icFacebook,
                              width: AppDimens.size_20,
                              height: AppDimens.size_20,
                            ),
                            SizedBox(width: AppDimens.size_12),
                            BaseTextLabel(
                              AppLocalizations.current.loginWithFacebook,
                              fontSize: AppDimens.size_14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: AppDimens.size_24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          BaseTextLabel(
                            AppLocalizations.current.dontHaveAccount,
                            fontSize: AppDimens.size_14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMediumGrey,
                          ),
                          BaseButton(
                            type: BaseButtonType.text,
                            foregroundColor: AppColors.baseColor,
                            padding: EdgeInsets.symmetric(
                              horizontal: AppDimens.size_4,
                              vertical: AppDimens.size_4,
                            ),
                            staggerIndex: 6,
                            onTap: () {
                              context.push(AppRoutes.signup);
                            },
                            child: BaseTextLabel(
                              AppLocalizations.current.register,
                              fontSize: AppDimens.size_14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.baseColor,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppDimens.size_16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginLabel() {
    return Center(
      child: BaseTextLabel(
        AppLocalizations.current.login,
        fontSize: AppDimens.size_32,
        fontWeight: FontWeight.w700,
        color: AppColors.baseColor,
      ),
    );
  }

  Widget _buildLoginButton() {
    return BaseButton(
      type: BaseButtonType.primary,
      height: AppDimens.size_48,
      borderRadius: AppDimens.size_8,
      backgroundColor: AppColors.baseColor,
      borderColor: AppColors.baseColor,
      foregroundColor: AppColors.white,
      staggerIndex: 3,
      onTap: () async {
        // Kiểm tra validation của các trường input
        bool isUsernameValid = _usernameFieldKey.currentState?.isValid ?? false;
        bool isPasswordValid = _passwordFieldKey.currentState?.isValid ?? false;
        // ẩn bàn phím khi click đăng nhập
        FocusScope.of(context).unfocus();
        if (isUsernameValid && isPasswordValid) {
          final authCubit = BlocProvider.of<AuthCubit>(context);
          await authCubit.doLogin(
            userName: _usernameController.text.trim(),
            password: _passwordController.text.trim(),
          );
        }
      },
      child: BaseTextLabel(
        AppLocalizations.current.login,
        fontSize: AppDimens.size_16,
        fontWeight: FontWeight.w600,
        color: AppColors.white,
      ),
    );
  }

  Widget _buildBiometricLoginButton() {
    return BaseButton(
      onTap: () {
        context.read<AuthCubit>().doBiometricLogin();
      },
      type: BaseButtonType.outline,
      height: AppDimens.size_48,
      borderRadius: AppDimens.size_8,
      backgroundColor: AppColors.lightBackgroundAlt,
      borderColor: AppColors.secondaryBrand.withValues(alpha: 0.2),
      foregroundColor: AppColors.secondaryBrand,
      staggerIndex: 3,
      child: Center(child: _buildBiometricIcon()),
    );
  }

  Widget _buildBiometricIcon() {
    if (_biometricType == BiometricType.face) {
      return SvgPicture.asset(
        Assets.icons.icFaceId,
        width: AppDimens.size_20,
        height: AppDimens.size_20,
      );
    }
    return Icon(
      Icons.fingerprint,
      size: AppDimens.size_20,
      color: AppColors.gray,
    );
  }
}

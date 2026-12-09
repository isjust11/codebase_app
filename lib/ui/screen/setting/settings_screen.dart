import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:codebase_app/domain/data/models/user_model.dart';
import 'package:codebase_app/core/network/api_constant.dart';
import 'package:codebase_app/gen/assets.gen.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/app_color_tokens.dart';
import 'package:codebase_app/core/theme/dimens.dart';
import 'package:codebase_app/core/widgets/base_button.dart';
import 'package:codebase_app/core/widgets/base_loading.dart';
import 'package:codebase_app/core/widgets/base_network_image.dart';
import 'package:codebase_app/core/widgets/base_screen.dart';
import 'package:codebase_app/core/widgets/base_snack_bar.dart';
import 'package:codebase_app/core/widgets/custom_text_label.dart';
import 'package:go_router/go_router.dart';
import 'package:codebase_app/app/router/app_router.dart';
import 'package:codebase_app/blocs/cubit.dart';
import 'package:codebase_app/services/biometric_auth_service.dart';
import 'package:codebase_app/services/fcm_service.dart';
import 'package:flutter/foundation.dart';
import 'package:codebase_app/services/biometric_test_helper.dart';
import 'package:codebase_app/injection_container.dart' as getIt;
import 'package:codebase_app/domain/repositories/fcm_repository.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  bool _notificationsEnabled = true;
  bool _biometricEnabled = false;
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().getProfile();
    _loadBiometricStatus();
    _loadNotificationStatus();
  }

  Future<void> _loadBiometricStatus() async {
    final capability = await BiometricAuthService.checkBiometricCapability();
    final enabled = await BiometricAuthService.isBiometricEnabledInApp();

    setState(() {
      _biometricAvailable = capability == BiometricCapability.available;
      _biometricEnabled = enabled;
    });
  }

  Future<void> _loadNotificationStatus() async {
    final fcmService = FCMService(
      fcmRepository: getIt.getIt.get<FcmRepository>(),
    );
    setState(() {
      _notificationsEnabled = fcmService.notificationsEnabled;
    });
  }

  void _onLogout() async {
    await context.read<AuthCubit>().doLogout();
    if (!mounted) return;
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return BaseScreen(
      stateWidget: CustomBlocResult<AuthCubit, AuthState>(
        loadingState: (state) => state is AuthLoading,
        message: AppLocalizations.current.loading,
        size: AppDimens.size_32,
      ),
      hideAppBar: true,
      colorBg: tokens.surface,
      body: _buildLayoutSection(context, tokens),
    );
  }

  Widget _buildLayoutSection(BuildContext context, AppColorTokens tokens) {
    return BlocBuilder<AuthCubit, AuthState>(
      bloc: context.read<AuthCubit>(),
      builder: (context, state) {
        final user = switch (state) {
          AuthProfileLoaded(:final user) => user,
          AuthProfileUpdated(:final user) => user,
          AuthAuthenticated(:final auth) => auth.user,
          _ => null,
        };
        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(user, tokens)),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(child: _buildQuickActions(tokens)),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: _buildSettingsSection(context, tokens),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(child: _buildSupportSection(tokens)),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              sliver: SliverToBoxAdapter(
                child: _buildLogoutButton(context, tokens),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(UserModel? user, AppColorTokens tokens) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: InkWell(
          onTap: () => context.push(AppRoutes.profile),
          borderRadius: BorderRadius.circular(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: tokens.primary.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: (user?.picture == null || user!.picture!.isEmpty)
                    ? ColoredBox(
                        color: tokens.surfaceDisabled,
                        child: SvgPicture.asset(Assets.icons.icAvatar),
                      )
                    : BaseNetworkImage(
                        url: user.isSocialPlatform
                            ? user.picture
                            : ApiConstant.storageHost + user.picture!,
                        fit: BoxFit.cover,
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseTextLabel(
                      user?.fullName ??
                          user?.username ??
                          AppLocalizations.current.noName,
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                      color: tokens.title,
                    ),
                    const SizedBox(height: 4),
                    BaseTextLabel(
                      user?.username ?? AppLocalizations.current.noName,
                      fontSize: 13,
                      color: tokens.hint,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: tokens.hint),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(AppColorTokens tokens) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickActionCard(
            tokens: tokens,
            icon: Icons.edit_outlined,
            title: AppLocalizations.current.editProfile,
            subtitle: AppLocalizations.current.updateYourInfo,
            onTap: () => context.push(AppRoutes.updateProfile),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickActionCard(
            tokens: tokens,
            icon: Icons.shield_outlined,
            title: AppLocalizations.current.security,
            subtitle: AppLocalizations.current.privacySettings,
            onTap: () => context.push(AppRoutes.privacySecurity),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionCard({
    required AppColorTokens tokens,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.border.withValues(alpha: 0.45)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: tokens.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: tokens.primary, size: 22),
              ),
              const SizedBox(height: 10),
              BaseTextLabel(
                title,
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: tokens.title,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              BaseTextLabel(
                subtitle,
                fontSize: 11,
                color: tokens.hint,
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, AppColorTokens tokens) {
    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.border.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          _buildSettingItem(
            icon: Icons.language,
            title: AppLocalizations.current.language,
            subtitle: AppLocalizations.current.changeAppLanguage,
            trailing: _buildLanguageDropdown(context),
          ),
          _buildDivider(),
          _buildSettingItem(
            icon: Icons.palette,
            title: AppLocalizations.current.theme,
            subtitle: AppLocalizations.current.chooseAppAppearance,
            trailing: _buildThemeDropdown(context),
          ),
          _buildDivider(),
          _buildSettingItem(
            icon: Icons.color_lens_outlined,
            title: 'Brand',
            subtitle: 'Purple / Blue / Terracotta',
            trailing: _buildBrandDropdown(context),
          ),
          _buildDivider(),
          _buildSettingItem(
            icon: Icons.notifications,
            title: AppLocalizations.current.notifications,
            subtitle: AppLocalizations.current.manageNotifications,
            trailing: Switch(
              value: _notificationsEnabled,
              onChanged: (value) async {
                setState(() {
                  _notificationsEnabled = value;
                });
                await FCMService(
                  fcmRepository: getIt.getIt.get<FcmRepository>(),
                ).toggleNotifications(value);
              },
              activeThumbColor: AppColorTokens.of(context).primary,
            ),
          ),
          _buildDivider(),
          _buildSettingItem(
            icon: Icons.fingerprint,
            title: AppLocalizations.current.biometricLogin,
            subtitle: _getBiometricSubtitle(),
            trailing: Switch(
              value: _biometricEnabled,
              onChanged: _biometricAvailable ? _onBiometricToggle : null,
              activeThumbColor: AppColorTokens.of(context).primary,
            ),
          ),
          // Debug section chỉ hiển thị trong debug mode
          if (kDebugMode) ...[
            _buildDivider(),
            _buildSettingItem(
              icon: Icons.bug_report,
              title: 'Debug: Test Secure Storage',
              subtitle:
                  'Test flutter_secure_storage and biometric capabilities',
              trailing: IconButton(
                icon: Icon(Icons.play_arrow, color: AppColorTokens.of(context).primary),
                onPressed: () async {
                  await BiometricTestHelper.runAllTests();
                  _showSuccessMessage(
                    'Debug test completed. Check console logs.',
                  );
                },
              ),
            ),
            _buildDivider(),
            _buildSettingItem(
              icon: Icons.notifications,
              title: 'Debug: Test FCM',
              subtitle: 'Test FCM notifications',
              trailing: IconButton(
                icon: Icon(
                  Icons.arrow_forward_ios,
                  color: AppColorTokens.of(context).primary,
                ),
                onPressed: () async {
                  context.push(AppRoutes.fcmTest);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSupportSection(AppColorTokens tokens) {
    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.border.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          _buildSettingItem(
            icon: Icons.help_outline,
            title: AppLocalizations.current.helpCenter,
            subtitle: AppLocalizations.current.getHelpAndSupport,
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: AppDimens.size_16,
            ),
            onTap: () {
              context.push(AppRoutes.supportCenter);
            },
          ),
          _buildDivider(),
          _buildSettingItem(
            icon: Icons.feedback,
            title: AppLocalizations.current.sendFeedback,
            subtitle: AppLocalizations.current.shareYourThoughts,
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: AppDimens.size_16,
            ),
            onTap: () {
              context.push(AppRoutes.feedback);
            },
          ),
          _buildDivider(),
          _buildSettingItem(
            icon: Icons.info_outline,
            title: AppLocalizations.current.aboutApp,
            subtitle: AppLocalizations.current.version,
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: AppDimens.size_16,
            ),
            onTap: () {
              context.push(AppRoutes.aboutApp);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.size_12),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.size_20,
          vertical: AppDimens.size_12,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppDimens.size_8),
              decoration: BoxDecoration(
                color: AppColorTokens.of(context).primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppDimens.size_8),
              ),
              child: Icon(
                icon,
                color: AppColorTokens.of(context).primary,
                size: AppDimens.size_20,
              ),
            ),
            const SizedBox(width: AppDimens.size_16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BaseTextLabel(
                    title,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: AppColorTokens.of(context).title,
                  ),
                  const SizedBox(height: 2),
                  BaseTextLabel(
                    subtitle,
                    fontSize: 12,
                    color: AppColorTokens.of(context).hint,
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    final tokens = AppColorTokens.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 1,
      color: tokens.border.withValues(alpha: 0.45),
    );
  }

  Widget _buildLanguageDropdown(BuildContext context) {
    return BlocBuilder<LanguageCubit, String>(
      builder: (context, lang) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.size_12),
          decoration: BoxDecoration(
            color: AppColorTokens.of(context).primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppDimens.size_8),
            border: Border.all(
              color: AppColorTokens.of(context).primary.withValues(alpha: 0.3),
            ),
          ),
          child: DropdownButton<String>(
            value: lang,
            underline: const SizedBox(),
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: AppColorTokens.of(context).primary,
            ),
            items: const [
              DropdownMenuItem(value: 'vi', child: Text('Tiếng Việt')),
              DropdownMenuItem(value: 'en', child: Text('English')),
            ],
            onChanged: (value) {
              if (value != null) {
                context.read<LanguageCubit>().changeLanguage(value);
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildThemeDropdown(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeState>(
      builder: (context, themeState) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.size_12),
          decoration: BoxDecoration(
            color: AppColorTokens.of(context).primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppDimens.size_8),
            border: Border.all(
              color: AppColorTokens.of(context).primary.withValues(alpha: 0.3),
            ),
          ),
          child: DropdownButton<String>(
            value: themeState.mode,
            underline: const SizedBox(),
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: AppColorTokens.of(context).primary,
            ),
            items: [
              DropdownMenuItem(
                value: 'light',
                child: Text(AppLocalizations.current.light),
              ),
              DropdownMenuItem(
                value: 'dark',
                child: Text(AppLocalizations.current.dark),
              ),
            ],
            onChanged: (String? value) {
              if (value != null) {
                context.read<ThemeCubit>().changeMode(value);
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildBrandDropdown(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeState>(
      builder: (context, themeState) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.size_12),
          decoration: BoxDecoration(
            color: AppColorTokens.of(context).primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppDimens.size_8),
            border: Border.all(
              color: AppColorTokens.of(context).primary.withValues(alpha: 0.3),
            ),
          ),
          child: DropdownButton<String>(
            value: themeState.brand,
            underline: const SizedBox(),
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: AppColorTokens.of(context).primary,
            ),
            items: const [
              DropdownMenuItem(value: AppBrand.purple, child: Text('Purple')),
              DropdownMenuItem(value: AppBrand.blue, child: Text('Blue')),
              DropdownMenuItem(
                value: AppBrand.terracotta,
                child: Text('Terracotta'),
              ),
            ],
            onChanged: (String? value) {
              if (value != null) {
                context.read<ThemeCubit>().changeBrand(value);
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildLogoutButton(BuildContext context, AppColorTokens tokens) {
    return BaseButton(
      type: BaseButtonType.danger,
      title: AppLocalizations.current.logout,
      borderRadius: 12,
      animateOnInit: false,
      onTap: _onLogout,
    );
  }

  String _getBiometricSubtitle() {
    if (!_biometricAvailable) {
      return AppLocalizations.current.biometricNotAvailable;
    }
    return AppLocalizations.current.useFingerprintOrFaceID;
  }

  Future<void> _onBiometricToggle(bool value) async {
    if (value) {
      await _enableBiometric();
    } else {
      _disableBiometric();
    }
  }

  Future<void> _enableBiometric() async {
    try {
      final authCubit = context.read<AuthCubit>();

      // Kiểm tra xem có thông tin đăng nhập nào không
      final credentials = await BiometricAuthService.getStoredCredentials();
      final socialInfo = await BiometricAuthService.getStoredSocialLoginInfo();

      if (credentials != null) {
        // Bật sinh trắc học với thông tin đăng nhập thông thường
        await authCubit.toggleBiometric(
          true,
          username: credentials['username'],
          password: credentials['password'],
        );
      } else if (socialInfo != null) {
        // Bật sinh trắc học với thông tin social login
        await authCubit.toggleBiometric(true);
      } else {
        throw Exception(AppLocalizations.current.noLoginInfo);
      }

      setState(() {
        _biometricEnabled = true;
      });

      _showSuccessMessage(AppLocalizations.current.biometricSetupSuccess);
    } catch (e) {
      _showErrorMessage(e.toString());
    }
  }

  Future<void> _disableBiometric() async {
    try {
      final authCubit = context.read<AuthCubit>();
      await authCubit.toggleBiometric(false);

      setState(() {
        _biometricEnabled = false;
      });

      _showSuccessMessage(AppLocalizations.current.biometricDisabled);
    } catch (e) {
      _showErrorMessage(e.toString());
    }
  }

  void _showSuccessMessage(String message) {
    BaseSnackBar.success(context, message);
  }

  void _showErrorMessage(String message) {
    BaseSnackBar.error(context, message);
  }
}

import 'package:flutter/material.dart';
import 'package:codebase_app/core/theme/colors.dart';

/// Brand ids persisted by [ThemeCubit].
abstract class AppBrand {
  static const purple = 'purple';
  static const blue = 'blue';
  static const terracotta = 'terracotta';

  static const values = [purple, blue, terracotta];

  static String normalize(String? value) {
    if (value != null && values.contains(value)) return value;
    return purple;
  }
}

/// Semantic colors inherited from [ThemeData.extensions].
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  final Color primary;
  final LinearGradient primaryGradient;
  final Color secondary;
  final Color border;
  final Color borderFocus;
  final Color surface;
  final Color surfaceDisabled;
  final Color onPrimary;
  final Color title;
  final Color hint;
  final Color error;

  const AppColorTokens({
    required this.primary,
    required this.primaryGradient,
    required this.secondary,
    required this.border,
    required this.borderFocus,
    required this.surface,
    required this.surfaceDisabled,
    required this.onPrimary,
    required this.title,
    required this.hint,
    required this.error,
  });

  static AppColorTokens of(BuildContext context) {
    return Theme.of(context).extension<AppColorTokens>() ??
        forBrand(AppBrand.purple, Theme.of(context).brightness);
  }

  static AppColorTokens forBrand(String brand, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    switch (AppBrand.normalize(brand)) {
      case AppBrand.blue:
        return _blue(isDark);
      case AppBrand.terracotta:
        return _terracotta(isDark);
      case AppBrand.purple:
      default:
        return _purple(isDark);
    }
  }

  static AppColorTokens _purple(bool isDark) {
    return AppColorTokens(
      primary: AppColors.baseColor,
      primaryGradient: AppColors.baseColorGradient,
      secondary: AppColors.secondaryBrand,
      border: isDark ? const Color(0xFF5A5A5A) : AppColors.border,
      borderFocus: AppColors.focusBorder,
      surface: isDark ? const Color(0xFF2A2A2A) : AppColors.white,
      surfaceDisabled: isDark ? const Color(0xFF3A3A3A) : AppColors.disable,
      onPrimary: AppColors.white,
      title: isDark ? AppColors.white : AppColors.colorTitle,
      hint: AppColors.hintTextColor,
      error: AppColors.colorError,
    );
  }

  static AppColorTokens _blue(bool isDark) {
    const primary = AppColors.primaryBlue;
    return AppColorTokens(
      primary: primary,
      primaryGradient: const LinearGradient(
        colors: [Color(0xFF4B9BFF), Color(0xFF1967D2)],
        begin: FractionalOffset.topCenter,
        end: FractionalOffset.bottomCenter,
        tileMode: TileMode.mirror,
      ),
      secondary: AppColors.veryDarkBlue,
      border: isDark ? const Color(0xFF4A5568) : AppColors.inputBorderLight,
      borderFocus: const Color(0xFF71ADE7),
      surface: isDark ? const Color(0xFF1E2430) : AppColors.white,
      surfaceDisabled: isDark ? const Color(0xFF2A3140) : AppColors.disable,
      onPrimary: AppColors.white,
      title: isDark ? AppColors.white : AppColors.darkBlueText,
      hint: AppColors.textHintGrey,
      error: AppColors.errorRed,
    );
  }

  static AppColorTokens _terracotta(bool isDark) {
    const primary = AppColors.primaryBrand;
    return AppColorTokens(
      primary: primary,
      primaryGradient: const LinearGradient(
        colors: [Color(0xFFD99474), Color(0xFFCD7957)],
        begin: FractionalOffset.topCenter,
        end: FractionalOffset.bottomCenter,
        tileMode: TileMode.mirror,
      ),
      secondary: AppColors.brandButtonVariant,
      border: isDark ? const Color(0xFF5C5048) : AppColors.inputBorderLight2,
      borderFocus: const Color(0xFFDA9B81),
      surface: isDark ? const Color(0xFF2A2420) : AppColors.white,
      surfaceDisabled: isDark
          ? const Color(0xFF3A322C)
          : AppColors.cardBackground,
      onPrimary: AppColors.white,
      title: isDark ? AppColors.white : AppColors.textDark,
      hint: AppColors.textLightGrey,
      error: AppColors.errorRed,
    );
  }

  @override
  AppColorTokens copyWith({
    Color? primary,
    LinearGradient? primaryGradient,
    Color? secondary,
    Color? border,
    Color? borderFocus,
    Color? surface,
    Color? surfaceDisabled,
    Color? onPrimary,
    Color? title,
    Color? hint,
    Color? error,
  }) {
    return AppColorTokens(
      primary: primary ?? this.primary,
      primaryGradient: primaryGradient ?? this.primaryGradient,
      secondary: secondary ?? this.secondary,
      border: border ?? this.border,
      borderFocus: borderFocus ?? this.borderFocus,
      surface: surface ?? this.surface,
      surfaceDisabled: surfaceDisabled ?? this.surfaceDisabled,
      onPrimary: onPrimary ?? this.onPrimary,
      title: title ?? this.title,
      hint: hint ?? this.hint,
      error: error ?? this.error,
    );
  }

  @override
  AppColorTokens lerp(ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) return this;
    return AppColorTokens(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryGradient: LinearGradient.lerp(
        primaryGradient,
        other.primaryGradient,
        t,
      )!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderFocus: Color.lerp(borderFocus, other.borderFocus, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceDisabled: Color.lerp(surfaceDisabled, other.surfaceDisabled, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      title: Color.lerp(title, other.title, t)!,
      hint: Color.lerp(hint, other.hint, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}

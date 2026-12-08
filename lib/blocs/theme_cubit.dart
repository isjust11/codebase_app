import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:codebase_app/core/storage/shared_preference.dart';
import 'package:codebase_app/core/theme/app_color_tokens.dart';

class AppThemeState {
  final String mode;
  final String brand;

  const AppThemeState({
    this.mode = 'light',
    this.brand = AppBrand.purple,
  });

  AppThemeState copyWith({String? mode, String? brand}) {
    return AppThemeState(
      mode: mode ?? this.mode,
      brand: brand ?? this.brand,
    );
  }
}

class ThemeCubit extends Cubit<AppThemeState> {
  ThemeCubit({String mode = 'light', String brand = AppBrand.purple})
    : super(
        AppThemeState(
          mode: mode == 'dark' ? 'dark' : 'light',
          brand: AppBrand.normalize(brand),
        ),
      );

  void changeMode(String mode) async {
    final next = mode == 'dark' ? 'dark' : 'light';
    await SharedPreferenceUtil.setCurrentTheme(next);
    emit(state.copyWith(mode: next));
  }

  /// Keeps older call sites that only switched light/dark.
  void changeTheme(String theme) => changeMode(theme);

  void changeBrand(String brand) async {
    final next = AppBrand.normalize(brand);
    await SharedPreferenceUtil.setCurrentBrand(next);
    emit(state.copyWith(brand: next));
  }
}

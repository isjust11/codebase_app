import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:codebase_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:codebase_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:codebase_app/domain/data/models/models.dart';
import 'package:codebase_app/core/network/api_constant.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/colors.dart';
import 'package:codebase_app/core/theme/dimens.dart';
import 'package:codebase_app/core/widgets/base_appbar.dart';
import 'package:codebase_app/features/home/presentation/home_body.dart';
import 'package:codebase_app/modules/content/news/presentation/screens/news_list_screen.dart';
import 'package:codebase_app/core/widgets/widget.dart';
import 'package:codebase_app/routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UserModel? user;

  void _navigateToNotificationList(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NewsListScreen(isShowBackButton: true),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().getProfile();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      onBackPress: null,
      body: HomeBody(),
      floatingButton: null,
      bottomNavigationBar: null,
      hiddenIconBack: true,
      customAppBar: BaseAppBar(
        title: '',
        showBackButton: false,
        customTitle: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                if (state is AuthLoading) {
                  return SizedBox(
                    width: AppDimens.SIZE_40,
                    height: AppDimens.SIZE_40,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.white,
                      ),
                    ),
                  );
                } else if (state is AuthFailure) {
                  return CircleAvatar(
                    radius: AppDimens.SIZE_20,
                    backgroundColor: AppColors.inputBorderLight,
                    child: Icon(
                      Icons.error,
                      color: AppColors.white,
                      size: AppDimens.SIZE_20,
                    ),
                  );
                }
                final user = state is AuthProfileLoaded
                    ? state.user
                    : state is AuthProfileUpdated
                        ? state.user
                        : state is AuthAuthenticated
                            ? state.auth.user
                            : null;
                if (user?.picture == null) {
                  return InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, Routes.profileScreen);
                    },
                    child: CircleAvatar(
                      radius: AppDimens.SIZE_20,
                      backgroundColor: AppColors.inputBorderLight,
                      child: Icon(
                        Icons.person,
                        color: AppColors.white,
                        size: AppDimens.SIZE_20,
                      ),
                    ),
                  );
                }
                return InkWell(
                  onTap: () {
                    Navigator.pushNamed(context, Routes.profileScreen);
                  },
                  child: CircleAvatar(
                    radius: AppDimens.SIZE_20,
                    backgroundColor: AppColors.inputBorderLight,
                    child: ClipOval(
                      child: BaseNetworkImage(
                        url: user?.isSocialPlatform ?? false
                            ? user?.picture
                            : ApiConstant.storageHost + (user?.picture ?? ''),
                        fit: BoxFit.cover,
                        showShimmer: false,
                      ),
                    ),
                  ),
                );
              },
            ),
            SizedBox(width: AppDimens.SIZE_10),
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                final user = state is AuthProfileLoaded
                    ? state.user
                    : state is AuthProfileUpdated
                        ? state.user
                        : state is AuthAuthenticated
                            ? state.auth.user
                            : null;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextLabel(
                      AppLocalizations.current.hello,
                      color: AppColors.white,
                      fontSize: AppDimens.SIZE_12,
                      fontWeight: FontWeight.w400,
                    ),
                    SizedBox(height: AppDimens.SIZE_4),
                    CustomTextLabel(
                      user?.fullName ?? user?.username ?? 'Guest',
                      color: AppColors.white,
                      fontSize: AppDimens.SIZE_14,
                      fontWeight: FontWeight.w500,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              _navigateToNotificationList(context);
            },

            icon: Icon(Icons.notifications_none, color: AppColors.white),
          ),
        ],
      ),
    );
  }
}

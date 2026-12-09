import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:codebase_app/app/router/app_router.dart';
import 'package:codebase_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:codebase_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:codebase_app/domain/data/models/models.dart';
import 'package:codebase_app/core/network/api_constant.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/features/home/presentation/home_body.dart';
import 'package:codebase_app/core/widgets/widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().getProfile();
  }

  UserModel? _userFrom(AuthState state) {
    return switch (state) {
      AuthProfileLoaded(:final user) => user,
      AuthProfileUpdated(:final user) => user,
      AuthAuthenticated(:final auth) => auth.user,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);

    return BaseScreen(
      hideAppBar: true,
      colorBg: tokens.surface,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
              child: Row(
                children: [
                  Expanded(child: _GreetingHeader(userOf: _userFrom)),
                  IconButton(
                    tooltip: AppLocalizations.current.news,
                    onPressed: () => context.push(AppRoutes.newsList),
                    icon: Icon(
                      Icons.notifications_none_rounded,
                      color: tokens.title,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Expanded(child: HomeBody()),
        ],
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  final UserModel? Function(AuthState state) userOf;

  const _GreetingHeader({required this.userOf});

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final user = userOf(state);
        final name = user?.fullName ?? user?.username ?? 'Guest';
        final picture = user?.picture;
        final avatarUrl = picture == null || picture.isEmpty
            ? null
            : (user?.isSocialPlatform ?? false)
                ? picture
                : ApiConstant.storageHost + picture;

        return InkWell(
          onTap: () => context.push(AppRoutes.profile),
          borderRadius: BorderRadius.circular(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: tokens.primary.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: avatarUrl == null
                    ? ColoredBox(
                        color: tokens.surfaceDisabled,
                        child: Icon(
                          Icons.person_rounded,
                          color: tokens.hint,
                          size: 22,
                        ),
                      )
                    : BaseNetworkImage(
                        url: avatarUrl,
                        fit: BoxFit.cover,
                        showShimmer: false,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseTextLabel(
                      AppLocalizations.current.hello,
                      color: tokens.hint,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    const SizedBox(height: 2),
                    BaseTextLabel(
                      name,
                      color: tokens.title,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

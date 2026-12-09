import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:codebase_app/app/router/app_router.dart';
import 'package:codebase_app/modules/content/folk_medicine/presentation/bloc/folk_medicine_event.dart';
import 'package:codebase_app/modules/content/folk_medicine/presentation/bloc/folk_medicine_state.dart';
import 'package:codebase_app/blocs/cubit.dart';
import 'package:codebase_app/core/network/api_constant.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/modules/content/folk_medicine/presentation/screens/detail/folk_medicine_detail_screen.dart';
import 'package:codebase_app/core/widgets/header_typing_widget.dart';
import 'package:codebase_app/core/widgets/widget.dart';

class HomeBody extends StatefulWidget {
  const HomeBody({super.key});

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  @override
  void initState() {
    super.initState();
    context.read<FolkMedicineBloc>().add(
      LoadFolkMedicineList(page: 1, size: 10, search: ''),
    );
    context.read<NewsBloc>().add(LoadNewsList(page: 1, size: 10, search: ''));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);

    return ColoredBox(
      color: tokens.surface,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            sliver: SliverToBoxAdapter(
              child: BaseEnter(child: const HeaderTypingWidget()),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: BaseEnter(
                staggerIndex: 1,
                child: _ModuleShortcuts(tokens: tokens),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: BaseEnter(
                staggerIndex: 2,
                child: _SectionHeader(
                  title: AppLocalizations.current.featuredMedicine,
                  tokens: tokens,
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverToBoxAdapter(
            child: BaseEnter(
              staggerIndex: 3,
              child: _FolkMedicineStrip(tokens: tokens),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: BaseEnter(
                staggerIndex: 4,
                child: _SectionHeader(
                  title: AppLocalizations.current.news,
                  tokens: tokens,
                  actionLabel: AppLocalizations.current.viewMore,
                  onAction: () => context.push(AppRoutes.newsList),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverToBoxAdapter(
            child: BaseEnter(
              staggerIndex: 5,
              child: _NewsStrip(tokens: tokens),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final AppColorTokens tokens;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({
    required this.title,
    required this.tokens,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: BaseTextLabel(
            title,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: tokens.title,
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: tokens.primary,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                BaseTextLabel(
                  actionLabel,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: tokens.primary,
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: tokens.primary,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ModuleShortcuts extends StatelessWidget {
  final AppColorTokens tokens;

  const _ModuleShortcuts({required this.tokens});

  @override
  Widget build(BuildContext context) {
    final items = [
      _Shortcut(
        label: AppLocalizations.current.tips,
        icon: Icons.lightbulb_outline_rounded,
        onTap: () => context.push(AppRoutes.tipList),
      ),
      _Shortcut(
        label: AppLocalizations.current.youKnow,
        icon: Icons.menu_book_outlined,
        onTap: () => context.push(AppRoutes.knowledgeList),
      ),
      _Shortcut(
        label: AppLocalizations.current.discovery,
        icon: Icons.explore_outlined,
        onTap: () => context.push(AppRoutes.discovery),
      ),
      _Shortcut(
        label: 'Thiệp',
        icon: Icons.card_giftcard_rounded,
        onTap: () => context.push(AppRoutes.inviteHome),
      ),
    ];

    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: _ShortcutTile(item: items[i], tokens: tokens)),
        ],
      ],
    );
  }
}

class _Shortcut {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _Shortcut({
    required this.label,
    required this.icon,
    required this.onTap,
  });
}

class _ShortcutTile extends StatelessWidget {
  final _Shortcut item;
  final AppColorTokens tokens;

  const _ShortcutTile({required this.item, required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.border.withValues(alpha: 0.45)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: tokens.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.icon, size: 22, color: tokens.primary),
                ),
                const SizedBox(height: 8),
                BaseTextLabel(
                  item.label,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: tokens.title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FolkMedicineStrip extends StatelessWidget {
  final AppColorTokens tokens;

  const _FolkMedicineStrip({required this.tokens});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 168,
      child: BlocBuilder<FolkMedicineBloc, FolkMedicineState>(
        buildWhen: (prev, curr) =>
            curr is FolkMedicineListLoaded ||
            curr is FolkMedicineLoading ||
            curr is FolkMedicineError,
        builder: (context, state) {
          if (state is FolkMedicineLoading) {
            return const Center(child: LoadingTemplate.inline());
          }
          if (state is! FolkMedicineListLoaded ||
              state.folkMedicineList.isEmpty) {
            return const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: EmptyData(),
            );
          }

          final items = state.folkMedicineList;
          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return _MediaCard(
                tokens: tokens,
                width: 148,
                imageUrl: ApiConstant.storageHost + (item.thumbnail ?? ''),
                title: item.title ?? '',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          FolkMedicineDetailScreen(folkMedicine: item),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _NewsStrip extends StatelessWidget {
  final AppColorTokens tokens;

  const _NewsStrip({required this.tokens});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 176,
      child: BlocBuilder<NewsBloc, NewsState>(
        buildWhen: (prev, curr) =>
            curr is NewsListLoaded ||
            curr is NewsLoading ||
            curr is NewsError,
        builder: (context, state) {
          if (state is NewsLoading) {
            return const Center(child: LoadingTemplate.inline());
          }
          if (state is! NewsListLoaded || state.newsList.isEmpty) {
            return const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: EmptyData(),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: state.newsList.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final news = state.newsList[index];
              return _MediaCard(
                tokens: tokens,
                width: 200,
                imageUrl: ApiConstant.storageHost + (news.thumbnail ?? ''),
                title: news.title ?? '',
                onTap: () => context.pushNewsDetail(news),
              );
            },
          );
        },
      ),
    );
  }
}

class _MediaCard extends StatelessWidget {
  final AppColorTokens tokens;
  final double width;
  final String imageUrl;
  final String title;
  final VoidCallback onTap;

  const _MediaCard({
    required this.tokens,
    required this.width,
    required this.imageUrl,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          width: width,
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.border.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: BaseNetworkImage(
                    url: imageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: BaseTextLabel(
                    title,
                    maxLines: 2,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: tokens.title,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:codebase_app/app/router/app_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scale_size/scale_size.dart';
import 'package:codebase_app/domain/data/models/models.dart';
import 'package:codebase_app/core/network/network.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/app_color_tokens.dart';
import 'package:codebase_app/core/widgets/widget.dart';
import 'package:codebase_app/modules/content/discovery/presentation/bloc/discovery.dart';

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final PageController _featuredPageController = PageController();
  int _currentFeaturedIndex = 0;
  final List<String> _searchData = ['lừa đảo', 'ốm', 'còi xương'];
  @override
  void initState() {
    super.initState();
    _startFeaturedCarousel();
    // Load discovery data
    context.read<DiscoveryBloc>().add(
      LoadDiscoveryData(1, 5, searchData: _searchData),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _featuredPageController.dispose();
    super.dispose();
  }

  void _startFeaturedCarousel() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _nextFeaturedItem();
      }
    });
  }

  void _nextFeaturedItem() {
    if (_featuredPageController.hasClients) {
      // Get current state to access featured items
      final currentState = context.read<DiscoveryBloc>().state;
      if (currentState is DiscoveryDataLoaded) {
        final nextIndex =
            (_currentFeaturedIndex + 1) % currentState.featuredItems.length;
        _featuredPageController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    }
    _startFeaturedCarousel();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      colorBg: AppColorTokens.of(context).surface,
      title: AppLocalizations.current.discovery,
      customAppBar: _buildAppBar(context),
      body: BlocBuilder<DiscoveryBloc, DiscoveryState>(
        builder: (context, state) {
          if (state is DiscoveryLoading) {
            return const LoadingTemplate();
          } else if (state is DiscoveryError) {
            final tokens = AppColorTokens.of(context);
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48.sw, color: tokens.error),
                  SizedBox(height: 16.sw),
                  BaseTextLabel(
                    state.message,
                    fontSize: 16.sw,
                    color: tokens.title,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.sw),
                  BaseButton(
                    type: BaseButtonType.primary,
                    title: AppLocalizations.current.tryAgain,
                    animateOnInit: false,
                    onTap: () {
                      context.read<DiscoveryBloc>().add(
                        LoadDiscoveryData(1, 5, searchData: _searchData),
                      );
                    },
                  ),
                ],
              ),
            );
          } else if (state is DiscoveryDataLoaded) {
            return _buildMainContent(state);
          } else if (state is DiscoverySearchLoaded) {
            return _buildSearchResults(state.searchResults);
          } else if (state is DiscoveryEmpty) {
            return _buildEmptyState(state.message);
          }
          return const LoadingTemplate();
        },
      ),
    );
  }

  SearchAppBar _buildAppBar(BuildContext context) {
    return SearchAppBar(
      title: AppLocalizations.current.discovery,
      showBackButton: true,
            onSearchChanged: (value) {
        if (value.isNotEmpty) {
          context.read<DiscoveryBloc>().add(SearchDiscovery(value));
        } else {
          context.read<DiscoveryBloc>().add(
            LoadDiscoveryData(1, 5, searchData: _searchData),
          );
        }
      },
      onSearchCanceled: () {
        context.read<DiscoveryBloc>().add(
          LoadDiscoveryData(1, 5, searchData: _searchData),
        );
      },
    );
  }

  Widget _buildMainContent(DiscoveryDataLoaded state) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildFeaturedSection(state.featuredItems),
          _buildTrendingSection(state.trendingItems),
          _buildRecommendedSection(state.recommendedItems),
        ],
      ),
    );
  }

  Widget _buildSearchResults(List<NewsModel> searchResults) {
    if (searchResults.isEmpty) {
      return _buildEmptySearchResults();
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.sw),
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final item = searchResults[index];
        return _buildSearchResultCard(item);
      },
    );
  }

  Widget _buildEmptySearchResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 48.sw, color: AppColorTokens.of(context).hint),
          SizedBox(height: 16.sw),
          BaseTextLabel(
            AppLocalizations.current.noSearchResults,
            fontSize: 16.sw,
            color: AppColorTokens.of(context).title,
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: 8.sw),
          BaseTextLabel(
            AppLocalizations.current.tryDifferentKeywords,
            fontSize: 14.sw,
            color: AppColorTokens.of(context).hint,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 48.sw,
            color: AppColorTokens.of(context).hint,
          ),
          SizedBox(height: 16.sw),
          BaseTextLabel(
            message,
            fontSize: 16.sw,
            color: AppColorTokens.of(context).title,
            fontWeight: FontWeight.w600,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.sw),
          ElevatedButton(
            onPressed: () {
              context.read<DiscoveryBloc>().add(
                LoadDiscoveryData(1, 5, searchData: _searchData),
              );
            },
            child: Text(AppLocalizations.current.reload),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResultCard(NewsModel item) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.sw),
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface,
        borderRadius: BorderRadius.circular(12.sw),
        boxShadow: [
          BoxShadow(
            color: AppColorTokens.of(context).border.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          // Navigate to item detail
        },
        borderRadius: BorderRadius.circular(12.sw),
        child: Padding(
          padding: EdgeInsets.all(16.sw),
          child: Row(
            children: [
              Container(
                width: 80.sw,
                height: 80.sw,
                decoration: BoxDecoration(
                  color: AppColorTokens.of(context).surfaceDisabled,
                  borderRadius: BorderRadius.circular(8.sw),
                ),
                child: Icon(
                  Icons.article_outlined,
                  size: 32.sw,
                  color: AppColorTokens.of(context).hint,
                ),
              ),
              SizedBox(width: 12.sw),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseTextLabel(
                      item.title,
                      fontSize: 14.sw,
                      fontWeight: FontWeight.w600,
                      color: AppColorTokens.of(context).title,
                      maxLines: 2,
                    ),
                    if (item.summary != null && item.summary!.isNotEmpty) ...[
                      SizedBox(height: 4.sw),
                      BaseTextLabel(
                        item.summary!,
                        fontSize: 12.sw,
                        color: AppColorTokens.of(context).hint,
                        maxLines: 2,
                      ),
                    ],
                    SizedBox(height: 8.sw),
                    Row(
                      children: [
                        Icon(
                          Icons.visibility,
                          size: 14.sw,
                          color: AppColorTokens.of(context).hint,
                        ),
                        SizedBox(width: 4.sw),
                        BaseTextLabel(
                          '${item.interactionStats?.viewCount} ${AppLocalizations.current.views}',
                          fontSize: 12.sw,
                          color: AppColorTokens.of(context).hint,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedSection(List<NewsModel> featuredItems) {
    return Container(
      padding: EdgeInsets.all(16.sw),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Featured carousel
          _buildFeaturedCarousel(featuredItems),
          SizedBox(height: 24.sw),
          // Quick actions
          _buildQuickActions(),
          SizedBox(height: 24.sw),
          // Categories
          // _buildCategoriesSection(),
        ],
      ),
    );
  }

  Widget _buildFeaturedCarousel(List<NewsModel> featuredItems) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BaseTextLabel(
          AppLocalizations.current.featuredContent,
          fontSize: 18.sw,
          fontWeight: FontWeight.bold,
          color: AppColorTokens.of(context).title,
        ),
        SizedBox(height: 12.sw),
        featuredItems.isNotEmpty
            ? SizedBox(
                height: 200.sw,
                child: PageView.builder(
                  controller: _featuredPageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentFeaturedIndex = index;
                    });
                  },
                  itemCount: featuredItems.length,
                  itemBuilder: (context, index) {
                    final item = featuredItems[index];
                    return _buildFeaturedCard(item);
                  },
                ),
              )
            :
              // build empty box
              EmptyData(),
        SizedBox(height: 12.sw),
        // Page indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            featuredItems.length,
            (index) => Container(
              margin: EdgeInsets.symmetric(horizontal: 4.sw),
              width: 8.sw,
              height: 8.sw,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentFeaturedIndex == index
                    ? AppColorTokens.of(context).primary
                    : AppColorTokens.of(context).hint.withValues(alpha: 0.3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedCard(NewsModel item) {
    return InkWell(
      onTap: () {
        context.pushNewsDetail(item);
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.sw),

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.sw),
          boxShadow: [
            BoxShadow(
              color: AppColorTokens.of(context).border.withValues(alpha: 0.45),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.sw),
          child: Stack(
            children: [
              // Background image
              BaseNetworkImage(
                url: ApiConstant.storageHost + (item.thumbnail ?? ''),
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
              // Content
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: EdgeInsets.all(16.sw),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Type badge
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.sw,
                          vertical: 4.sw,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorTokens.of(context).primary,
                          borderRadius: BorderRadius.circular(4.sw),
                        ),
                        child: BaseTextLabel(
                          _getTypeLabel(item.category?.name ?? ''),
                          fontSize: 10.sw,
                          color: AppColorTokens.of(context).onPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8.sw),
                      // Title
                      BaseTextLabel(
                        item.title,
                        fontSize: 16.sw,
                        fontWeight: FontWeight.bold,
                        color: AppColorTokens.of(context).onPrimary,
                        maxLines: 2,
                      ),
                      SizedBox(height: 4.sw),
                      // Meta info
                      Row(
                        children: [
                          Icon(
                            Icons.visibility,
                            size: 12.sw,
                            color: AppColorTokens.of(context).onPrimary.withValues(alpha: 0.8),
                          ),
                          SizedBox(width: 4.sw),
                          BaseTextLabel(
                            '${item.interactionStats?.viewCount} ${AppLocalizations.current.views}',
                            fontSize: 12.sw,
                            color: AppColorTokens.of(context).onPrimary.withValues(alpha: 0.8),
                          ),
                          SizedBox(width: 16.sw),
                          Icon(
                            Icons.favorite,
                            size: 12.sw,
                            color: AppColorTokens.of(context).onPrimary.withValues(alpha: 0.8),
                          ),
                          SizedBox(width: 4.sw),
                          BaseTextLabel(
                            '${item.interactionStats?.likeCount} ${AppLocalizations.current.likes}',
                            fontSize: 12.sw,
                            color: AppColorTokens.of(context).onPrimary.withValues(alpha: 0.8),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BaseTextLabel(
          AppLocalizations.current.quickActions,
          fontSize: 18.sw,
          fontWeight: FontWeight.bold,
          color: AppColorTokens.of(context).title,
        ),
        SizedBox(height: 12.sw),
        Row(
          children: [
            Expanded(
              child: _buildQuickActionCard(
                icon: Icons.trending_up,
                title: AppLocalizations.current.trending,
                subtitle: AppLocalizations.current.exploreTrending,
                color: AppColorTokens.of(context).primary,
                onTap: () {
                  context.pushQuickAction(
                    actionType: 'trending',
                    title: AppLocalizations.current.trending,
                  );
                },
              ),
            ),
            SizedBox(width: 12.sw),
            Expanded(
              child: _buildQuickActionCard(
                icon: Icons.star,
                title: AppLocalizations.current.favorites,
                subtitle: AppLocalizations.current.yourFavorites,
                color: AppColorTokens.of(context).primary,
                onTap: () {
                  context.pushQuickAction(
                    actionType: 'favorites',
                    title: AppLocalizations.current.favorites,
                  );
                },
              ),
            ),
          ],
        ),
        SizedBox(height: 12.sw),
        Row(
          children: [
            Expanded(
              child: _buildQuickActionCard(
                icon: Icons.history,
                title: AppLocalizations.current.recent,
                subtitle: AppLocalizations.current.recentlyViewed,
                color: AppColorTokens.of(context).primary,
                onTap: () {
                  context.pushQuickAction(
                    actionType: 'recent',
                    title: AppLocalizations.current.recent,
                  );
                },
              ),
            ),
            SizedBox(width: 12.sw),
            Expanded(
              child: _buildQuickActionCard(
                icon: Icons.bookmark,
                title: AppLocalizations.current.bookmark,
                subtitle: AppLocalizations.current.savedItems,
                color: AppColorTokens.of(context).primary,
                onTap: () {
                  context.pushQuickAction(
                    actionType: 'bookmarks',
                    title: AppLocalizations.current.bookmark,
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Container(
      padding: EdgeInsets.all(16.sw),
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface,
        borderRadius: BorderRadius.circular(12.sw),
        boxShadow: [
          BoxShadow(
            color: AppColorTokens.of(context).border.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.sw),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40.sw,
              height: 40.sw,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.sw),
              ),
              child: Icon(icon, color: color, size: 20.sw),
            ),
            SizedBox(height: 8.sw),
            BaseTextLabel(
              title,
              fontSize: 14.sw,
              fontWeight: FontWeight.w600,
              color: AppColorTokens.of(context).title,
            ),
            SizedBox(height: 4.sw),
            BaseTextLabel(
              subtitle,
              fontSize: 12.sw,
              color: AppColorTokens.of(context).hint,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendingSection(List<NewsModel> trendingItems) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.sw),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseTextLabel(
            AppLocalizations.current.trending,
            fontSize: 18.sw,
            fontWeight: FontWeight.bold,
            color: AppColorTokens.of(context).title,
          ),
          SizedBox(height: 12.sw),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: trendingItems.length,
            itemBuilder: (context, index) {
              final item = trendingItems[index];
              return _buildTrendingCard(item);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTrendingCard(NewsModel item) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.sw),
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface,
        borderRadius: BorderRadius.circular(12.sw),
        boxShadow: [
          BoxShadow(
            color: AppColorTokens.of(context).border.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          // Track view and navigate to item detail
          context.pushNewsDetail(item);
        },
        borderRadius: BorderRadius.circular(12.sw),
        child: Row(
          children: [
            // Thumbnail
            SizedBox(
              width: 120.sw,
              height: 100.sw,
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12.sw),
                  bottomLeft: Radius.circular(12.sw),
                ),
                child: BaseNetworkImage(
                  url: ApiConstant.storageHost + (item.thumbnail ?? ''),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(16.sw),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Trend indicator
                    Row(
                      children: [
                        Icon(
                          Icons.trending_up,
                          size: 16.sw,
                          color: AppColorTokens.of(context).primary,
                        ),
                        SizedBox(width: 4.sw),
                        BaseTextLabel(
                          AppLocalizations.current.trending,
                          fontSize: 12.sw,
                          color: AppColorTokens.of(context).primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ],
                    ),
                    SizedBox(height: 8.sw),
                    // Title
                    BaseTextLabel(
                      item.title,
                      fontSize: 14.sw,
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).title,
                      maxLines: 2,
                    ),
                    SizedBox(height: 4.sw),
                    // Category
                    BaseTextLabel(
                      item.category?.name ?? '',
                      fontSize: 12.sw,
                      color: AppColorTokens.of(context).hint,
                    ),
                    SizedBox(height: 8.sw),
                    // Views
                    Row(
                      children: [
                        Icon(
                          Icons.visibility,
                          size: 14.sw,
                          color: AppColorTokens.of(context).hint,
                        ),
                        SizedBox(width: 4.sw),
                        BaseTextLabel(
                          '${item.interactionStats?.viewCount} ${AppLocalizations.current.views}',
                          fontSize: 12.sw,
                          color: AppColorTokens.of(context).hint,
                        ),
                        SizedBox(width: 4.sw),
                        Icon(
                          Icons.favorite,
                          size: 14.sw,
                          color: AppColorTokens.of(context).hint,
                        ),
                        SizedBox(width: 4.sw),
                        BaseTextLabel(
                          '${item.interactionStats?.likeCount} ${AppLocalizations.current.likesCount}',
                          fontSize: 12.sw,
                          color: AppColorTokens.of(context).hint,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendedSection(List<NewsModel> recommendedItems) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.sw),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseTextLabel(
            AppLocalizations.current.recommendedForYou,
            fontSize: 18.sw,
            fontWeight: FontWeight.bold,
            color: AppColorTokens.of(context).title,
          ),
          SizedBox(height: 12.sw),
          recommendedItems.isNotEmpty
              ? ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recommendedItems.length,
                  itemBuilder: (context, index) {
                    final item = recommendedItems[index];
                    return _buildRecommendedItem(item);
                  },
                )
              : Padding(padding: EdgeInsets.all(16.sw), child: EmptyData()),
        ],
      ),
    );
  }

  Widget _buildRecommendedItem(NewsModel item) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface,
        borderRadius: BorderRadius.circular(8.sw),
        boxShadow: [
          BoxShadow(
            color: AppColorTokens.of(context).border.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          // Track view and navigate to item detail
          context.read<DiscoveryBloc>().add(UpdateContentView(item.id ?? ''));
          // Navigate to item detail
        },
        borderRadius: BorderRadius.circular(8.sw),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8.sw),
                topRight: Radius.circular(8.sw),
              ),
              child: Container(
                width: double.infinity,
                height: 80.sw,
                color: AppColorTokens.of(context).surfaceDisabled,
                child: Icon(
                  Icons.article_outlined,
                  size: 32.sw,
                  color: AppColorTokens.of(context).hint,
                ),
              ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(8.sw),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseTextLabel(
                      item.title,
                      fontSize: 12.sw,
                      fontWeight: FontWeight.w600,
                      color: AppColorTokens.of(context).title,
                      maxLines: 1,
                    ),
                    SizedBox(height: 4.sw),
                    Row(
                      children: [
                        Icon(
                          Icons.visibility,
                          size: 10.sw,
                          color: AppColorTokens.of(context).hint,
                        ),
                        SizedBox(width: 2.sw),
                        BaseTextLabel(
                          '${item.interactionStats?.viewCount} ${AppLocalizations.current.views}',
                          fontSize: 10.sw,
                          color: AppColorTokens.of(context).hint,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'trending':
        return AppLocalizations.current.trending;
      case 'innovation':
        return AppLocalizations.current.innovation;
      case 'research':
        return AppLocalizations.current.research;
      default:
        return AppLocalizations.current.featured;
    }
  }
}

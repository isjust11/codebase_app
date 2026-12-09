import 'package:flutter/material.dart';
import 'package:codebase_app/app/router/app_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scale_size/scale_size.dart';
import 'package:codebase_app/blocs/base_bloc/base_state.dart';
import 'package:codebase_app/blocs/cubit.dart';
import 'package:codebase_app/domain/data/enums/category_type.dart';
import 'package:codebase_app/domain/data/models/models.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/app_color_tokens.dart';
import 'package:codebase_app/core/theme/dimens.dart';
import 'package:codebase_app/core/widgets/widget.dart';

class KnowledgeScreen extends StatefulWidget {
  const KnowledgeScreen({super.key});

  @override
  State<KnowledgeScreen> createState() => _KnowledgeScreenState();
}

class _KnowledgeScreenState extends State<KnowledgeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = '';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<CategoryCubit>().getCategories(
      categoryTypeCode: CategoryType.discovery.value,
      sortBy: 'sortOrder',
      sortType: 'DESC',
    );
    context.read<KnowledgeBloc>().add(
      LoadKnowledgeList(
        page: 1,
        size: 10,
        categoryId: _selectedCategory.isNotEmpty ? _selectedCategory : null,
        articleCode: CategoryType.discovery.value,
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return BaseScreen(
      colorBg: tokens.surface,
      title: AppLocalizations.current.knowledge,
      customAppBar: _buildAppBar(context),
      body: Column(
        children: [
          _buildCategoryFilter(),
          Expanded(
            child: BlocBuilder<KnowledgeBloc, KnowledgeState>(
              buildWhen: (prev, curr) => curr is KnowledgeListLoaded,
              builder: (context, state) {
                if (state is KnowledgeListLoaded) {
                  final filteredItems = _getFilteredItems(state.knowledgeList);
                  if (filteredItems.isEmpty) {
                    return _buildEmptyWidget();
                  }
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimens.size_8,
                      horizontal: AppDimens.size_8,
                    ),
                    child: ListView.separated(
                      scrollDirection: Axis.vertical,
                      itemCount: filteredItems.length,
                      separatorBuilder: (_, __) =>
                          SizedBox(width: AppDimens.size_12),
                      itemBuilder: (context, idx) {
                        final item = filteredItems[idx];
                        return _buildKnowledgeCard(item);
                      },
                    ),
                  );
                } else if (state is KnowledgeLoading) {
                  return const LoadingTemplate();
                } else if (state is KnowledgeError || state is KnowledgeEmpty) {
                  return _buildEmptyWidget();
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  SearchAppBar _buildAppBar(BuildContext context) {
    return SearchAppBar(
      title: AppLocalizations.current.knowledge,
      showBackButton: true,
            onSearchChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      onSearchCanceled: () {
        setState(() {
          _searchQuery = '';
        });
      },
    );
  }

  Widget _buildCategoryFilter() {
    final tokens = AppColorTokens.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.size_8,
        vertical: AppDimens.size_8,
      ),
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(
          bottom: BorderSide(color: tokens.border.withValues(alpha: 0.45)),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: BlocBuilder<CategoryCubit, BaseState>(
          builder: (context, state) {
            if (state is LoadedState<List<CategoryModel>>) {
              final categories = state.data;

              return Row(
                children: categories.map((category) {
                  final isSelected = _selectedCategory == category.id;
                  return Container(
                    margin: const EdgeInsets.only(right: AppDimens.size_8),
                    child: FilterChip(
                      label: BaseTextLabel(
                        category.name,
                        fontSize: AppDimens.size_12,
                        color: isSelected ? tokens.onPrimary : tokens.title,
                      ),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = (selected ? category.id : '')!;
                        });
                      },
                      backgroundColor: tokens.surfaceDisabled,
                      selectedColor: tokens.primary,
                      checkmarkColor: tokens.onPrimary,
                      side: BorderSide(
                        color: isSelected
                            ? tokens.primary
                            : tokens.border.withValues(alpha: 0.45),
                      ),
                    ),
                  );
                }).toList(),
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  List<NewsModel> _getFilteredItems(List<NewsModel> items) {
    List<NewsModel> filteredItems = items;

    // Filter by category
    if (_selectedCategory.isNotEmpty &&
        _selectedCategory != AppLocalizations.current.all) {
      filteredItems = filteredItems
          .where((item) => item.categoryId == _selectedCategory)
          .toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filteredItems = filteredItems
          .where(
            (item) =>
                item.title!.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                item.summary!.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                item.author!.name!.contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }

    return filteredItems;
  }

  Widget _buildKnowledgeCard(NewsModel item) {
    return CardColItemWidget(
      onTap: () => _navigateToKnowledgeDetail(item),
      title: item.title ?? '',
      summary: item.summary ?? '',
      thumbnail: item.thumbnail ?? '',
      category: item.category?.name ?? '',
      views: item.interactionStats?.viewCount ?? 0,
      author: item.author?.name ?? '',
      isLiked: (item.interactionStats?.likeCount ?? 0) > 0,
      isBookmarked: (item.interactionStats?.bookmarkCount ?? 0) > 0,
      actionButtons: null,
    );
  }

  Widget _buildEmptyWidget() {
    final tokens = AppColorTokens.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.school_outlined, size: 48.sw, color: tokens.hint),
          SizedBox(height: 16.sw),
          BaseTextLabel(
            AppLocalizations.current.noKnowledgeFound,
            fontSize: 14.sw,
            color: tokens.title,
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: 8.sw),
          BaseTextLabel(
            AppLocalizations.current.trySearchingWithDifferentKeywords,
            fontSize: 12.sw,
            color: tokens.hint,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _navigateToKnowledgeDetail(NewsModel item) {
    context.pushNewsDetail(item);
  }
}

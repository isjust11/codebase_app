import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/colors.dart';
import 'package:codebase_app/modules/content/search/presentation/screens/search_body_screen.dart';
import 'package:codebase_app/core/widgets/base_appbar.dart';
import 'package:codebase_app/core/widgets/widget.dart';
import 'package:codebase_app/modules/content/search/presentation/bloc/search.dart';
import 'package:codebase_app/injection_container.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  late SearchBloc _searchBloc;

  @override
  void initState() {
    super.initState();
    _searchBloc = getIt<SearchBloc>();
    _searchBloc.add(const SearchInitialized());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _searchBloc.add(SearchQueryChanged(query));
  }

  void _onSearchSubmitted() {
    if (_searchController.text.isNotEmpty) {
      _searchBloc.add(SearchSubmitted(_searchController.text));
    }
  }

  void _onSearchCanceled() {
    _searchController.clear();
    _searchBloc.add(const SearchCleared());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _searchBloc,
      child: BaseScreen(
        body: const SearchBodyScreen(),
        customAppBar: SearchAppBar(
          title: AppLocalizations.current.youCanSearch,
          showBackButton: true,
          backgroundColor: AppColors.secondaryBrand,
          searchController: _searchController,
          searchHint: 'Tìm kiếm thảo dược, bài thuốc...',
          onSearchChanged: _onSearchChanged,
          onSearchSubmitted: _onSearchSubmitted,
          onSearchCanceled: _onSearchCanceled,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:codebase_app/app/di/injection.dart';
import 'package:codebase_app/core/widgets/custom_bottom_navigation_bar.dart';
import 'package:codebase_app/core/widgets/widget.dart';
import 'package:codebase_app/domain/repositories/repositories.dart';
import 'package:codebase_app/features/home/presentation/home_screen.dart';
import 'package:codebase_app/modules/content/author/presentation/bloc/author_bloc.dart';
import 'package:codebase_app/modules/content/discovery/presentation/bloc/discovery_bloc.dart';
import 'package:codebase_app/modules/content/folk_medicine/presentation/bloc/folk_medicine_bloc.dart';
import 'package:codebase_app/modules/content/folk_medicine/presentation/screens/folk_medicine_menu_screen.dart';
import 'package:codebase_app/modules/content/herbal/presentation/bloc/herbal_bloc.dart';
import 'package:codebase_app/modules/content/herbal/presentation/screens/library_screen.dart';
import 'package:codebase_app/modules/content/knowledge/presentation/bloc/knowledge_bloc.dart';
import 'package:codebase_app/modules/content/news/presentation/bloc/news_bloc.dart';
import 'package:codebase_app/modules/content/news/presentation/screens/news_list_screen.dart';
import 'package:codebase_app/modules/content/tip/presentation/bloc/tip_bloc.dart';
import 'package:codebase_app/ui/screen/setting/settings_screen.dart';

/// App shell with bottom tabs. Scopes content-module blocs here (not app-wide).
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              NewsBloc(newsRepository: getIt.get<NewsRepository>()),
        ),
        BlocProvider(
          create: (_) => FolkMedicineBloc(
            folkMedicineRepository: getIt.get<FolkMedicineRepository>(),
          ),
        ),
        BlocProvider(
          create: (_) =>
              HerbalBloc(repository: getIt.get<HerbalRepository>()),
        ),
        BlocProvider(
          create: (_) =>
              AuthorBloc(repository: getIt.get<AuthorRepository>()),
        ),
        BlocProvider(
          create: (_) =>
              TipBloc(tipRepository: getIt.get<TipRepository>()),
        ),
        BlocProvider(
          create: (_) =>
              KnowledgeBloc(newsRepository: getIt.get<NewsRepository>()),
        ),
        BlocProvider(
          create: (_) => DiscoveryBloc(
            newsRepository: getIt.get<NewsRepository>(),
            categoryRepository: getIt.get<CategoryRepository>(),
            herbalRepository: getIt.get<HerbalRepository>(),
            authorRepository: getIt.get<AuthorRepository>(),
          ),
        ),
      ],
      child: const _MainShellBody(),
    );
  }
}

class _MainShellBody extends StatefulWidget {
  const _MainShellBody();

  @override
  State<_MainShellBody> createState() => _MainShellBodyState();
}

class _MainShellBodyState extends State<_MainShellBody> {
  int _selectedIndex = 0;

  static final List<Widget> _pages = <Widget>[
    const HomeScreen(),
    const NewsListScreen(),
    FolkMedicineMenuScreen(),
    LibraryScreen(),
    const SettingScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      hideAppBar: true,
      body: _pages[_selectedIndex],
      floatingButton: null,
      customAppBar: null,
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

/// Legacy alias used by [Routes.generateRoute].
typedef MainScreen = MainShell;

import 'package:flutter/material.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/modules/content/herbal/presentation/screens/library_body_screen.dart';
import 'package:codebase_app/core/widgets/widget.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return BaseScreen(
      colorBg: tokens.surface,
      customAppBar: BaseAppBar(
        centerTitle: true,
        title: AppLocalizations.current.library,
        showBackButton: false,
      ),
      body: const LibraryBodyScreen(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:codebase_app/blocs/base_bloc/base.dart';
import 'package:codebase_app/blocs/cubit.dart';
import 'package:codebase_app/domain/data/enums/enums.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/colors.dart';
import 'package:codebase_app/modules/content/folk_medicine/presentation/screens/folk_medicine_menu_body_screen.dart';
import 'package:codebase_app/core/widgets/base_appbar.dart';
import 'package:codebase_app/core/widgets/widget.dart';

class FolkMedicineMenuScreen extends StatelessWidget {
  const FolkMedicineMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      stateWidget: CustomLoading<CategoryCubit>(
        loadingState: (state) => state is LoadingState,
        errorState: (state) => state is ErrorState,
        emptyState: (state) => state is EmptyState,
        onRefresh: () => context.read<CategoryCubit>().getCategories(
          categoryTypeCode: CategoryType.folkMedicine.value,
        ),
        message: context.read<CategoryCubit>().state is LoadingState
            ? AppLocalizations.current.loading
            : context.read<CategoryCubit>().state is ErrorState
            ? (context.read<CategoryCubit>().state as ErrorState).message
                  .toString()
            : AppLocalizations.current.empty,
      ),
      customAppBar: BaseAppBar(
        centerTitle: true,
        title: AppLocalizations.current.featuredMedicine,
        showBackButton: false,
        backgroundColor: AppColors.secondaryBrand,
      ),
      body: FolkMedicineMenuBodyScreen(),
    );
  }
}

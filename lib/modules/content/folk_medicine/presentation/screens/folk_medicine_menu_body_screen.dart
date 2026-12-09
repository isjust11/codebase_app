import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:codebase_app/blocs/base_bloc/base_state.dart';
import 'package:codebase_app/blocs/cubit.dart';
import 'package:codebase_app/domain/data/models/models.dart';
import 'package:codebase_app/gen/assets.gen.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/modules/content/folk_medicine/presentation/screens/list/folk_medicine_list_screen.dart';
import 'package:codebase_app/core/widgets/widget.dart';

class FolkMedicineMenuBodyScreen extends StatefulWidget {
  const FolkMedicineMenuBodyScreen({super.key});

  @override
  State<FolkMedicineMenuBodyScreen> createState() =>
      _FolkMedicineMenuBodyScreenState();
}

class _FolkMedicineMenuBodyScreenState
    extends State<FolkMedicineMenuBodyScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CategoryCubit>().getCategories(
      categoryTypeCode: 'FolkMedicine',
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return BlocBuilder<CategoryCubit, BaseState>(
      builder: (context, state) {
        if (state is! LoadedState<List<CategoryModel>>) {
          return const SizedBox.shrink();
        }
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.92,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemCount: state.data.length,
          itemBuilder: (context, index) {
            return BaseEnter(
              staggerIndex: index.clamp(0, 6),
              child: _CategoryCard(
                category: state.data[index],
                tokens: tokens,
              ),
            );
          },
        );
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final CategoryModel category;
  final AppColorTokens tokens;

  const _CategoryCard({required this.category, required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  FolkMedicineListScreen(categoryId: category.id ?? ''),
            ),
          );
        },
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: tokens.border.withValues(alpha: 0.45)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: tokens.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: category.icon != null && category.icon!.isNotEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(12),
                            child: BaseNetworkImage(url: category.icon),
                          )
                        : SvgPicture.asset(
                            Assets.icons.icBaithuoc,
                            width: 36,
                            height: 36,
                            colorFilter: ColorFilter.mode(
                              tokens.primary,
                              BlendMode.srcIn,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                BaseTextLabel(
                  category.name ?? '',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: tokens.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
                if ((category.description ?? '').isNotEmpty) ...[
                  const SizedBox(height: 4),
                  BaseTextLabel(
                    category.description,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: tokens.hint,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

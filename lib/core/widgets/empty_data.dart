import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:codebase_app/gen/assets.gen.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/colors.dart';
import 'package:codebase_app/core/theme/dimens.dart';
import 'package:codebase_app/core/widgets/base_motion.dart';
import 'package:codebase_app/core/widgets/custom_text_label.dart';

class EmptyData extends StatelessWidget {
  final bool animateOnInit;
  final int staggerIndex;

  const EmptyData({
    super.key,
    this.animateOnInit = true,
    this.staggerIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return BaseEnter(
      animateOnInit: animateOnInit,
      staggerIndex: staggerIndex,
      begin: const Offset(0, 0.08),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(
              width: AppDimens.size_48,
              height: AppDimens.size_48,
              Assets.icons.boxEmpty,
              fit: BoxFit.contain,
              colorFilter: const ColorFilter.mode(
                AppColors.ff828282,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: AppDimens.size_4),
            CustomTextLabel(
              AppLocalizations.current.noDataAvailable,
              fontSize: AppDimens.size_12,
              fontWeight: FontWeight.w500,
              color: AppColors.colorTitle,
              textAlign: TextAlign.left,
            ),
          ],
        ),
      ),
    );
  }
}

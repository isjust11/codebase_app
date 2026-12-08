import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:scale_size/scale_size.dart';
import 'package:codebase_app/core/network/api_constant.dart';
import 'package:codebase_app/gen/assets.gen.dart';
import 'package:codebase_app/core/theme/colors.dart';
import 'package:codebase_app/core/theme/dimens.dart';
import 'package:codebase_app/core/widgets/base_network_image.dart';
import 'package:codebase_app/core/widgets/custom_text_label.dart';
import 'package:codebase_app/core/utils/common.dart';

class CardRowItemWidget extends StatelessWidget {
  final Function() onTap;
  final String title;
  final String? thumbnail;
  final String? createdAt;
  final String? summary;
  final Widget? listBottomAction;
  final EdgeInsets? margin;

  const CardRowItemWidget({
    super.key,
    required this.onTap,
    required this.title,
    this.thumbnail,
    this.createdAt,
    this.summary,
    this.listBottomAction,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.size_12),
      child: Container(
        margin: margin,
        padding: EdgeInsets.symmetric(
          horizontal: AppDimens.size_16,
          vertical: AppDimens.size_12,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppDimens.size_6),
          border: Border.all(
            color: AppColors.textHintGrey.withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.textDark.withValues(alpha: 0.1),
              blurRadius: AppDimens.size_4,
              offset: Offset(AppDimens.size_0, AppDimens.size_2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimens.size_8),
              child: BaseNetworkImage(
                height: 80.sh,
                width: 120.sw,
                url: ApiConstant.apiHost + (thumbnail ?? ''),
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: AppDimens.size_8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextLabel(
                    title,
                    fontSize: AppDimens.size_14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                    maxLines: 2,
                  ),
                  SizedBox(height: AppDimens.size_4),
                  summary != null && summary!.isNotEmpty
                      ? CustomTextLabel(
                          summary!.trim(),
                          fontSize: AppDimens.size_12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textDark.withValues(alpha: 0.6),
                          maxLines: 2,
                        )
                      : const SizedBox.shrink(),
                  SizedBox(height: AppDimens.size_8),
                  Row(
                    children: [
                      SvgPicture.asset(
                        Assets.icons.icTime,
                        width: AppDimens.size_14,
                        height: AppDimens.size_14,
                      ),
                      const SizedBox(width: AppDimens.size_2),
                      CustomTextLabel(
                        Common.formatDate(
                          createdAt,
                          format: 'dd/MM/yyyy HH:mm',
                        ),
                        fontSize: AppDimens.size_12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textDark.withValues(alpha: 0.6),
                        maxLines: 1,
                      ),
                    ],
                  ),
                  if (listBottomAction != null) listBottomAction!,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

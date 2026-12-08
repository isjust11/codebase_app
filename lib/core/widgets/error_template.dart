import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/base_button.dart';
import 'package:codebase_app/core/widgets/base_motion.dart';
import 'package:codebase_app/core/widgets/custom_text_label.dart';

class ErrorTemplate extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;
  final bool animateOnInit;
  final bool enableHaptics;

  const ErrorTemplate({
    super.key,
    this.message,
    required this.onRetry,
    this.animateOnInit = true,
    this.enableHaptics = true,
  });

  @override
  Widget build(BuildContext context) {
    return BaseEnter(
      animateOnInit: animateOnInit,
      begin: const Offset(0, 0.08),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomTextLabel(
            message ?? AppLocalizations.current.error_common,
            color: AppColors.errorRed,
            fontSize: AppDimens.size_14,
          ),
          const SizedBox(height: AppDimens.size_8),
          BaseButton(
            title: AppLocalizations.current.retry,
            animateOnInit: false,
            enableHaptics: enableHaptics,
            onTap: () {
              if (enableHaptics) {
                HapticFeedback.lightImpact();
              }
              onRetry();
            },
          ),
        ],
      ),
    );
  }
}

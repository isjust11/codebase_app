import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart' as material;
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/widget.dart';

enum CustomDialogVariant { success, confirm, error, info }

class CustomDialogUtil {
  static const _imgSuccess = 'assets/images/noti/ic_dialog_success.png';
  static const _imgConfirm = 'assets/images/noti/ic_dialog_confirm.png';
  static const _imgFail = 'assets/images/noti/ic_dialog_fail.png';

  static Future<T?> showDialogSuccess<T>(
    BuildContext context, {
    onSubmit,
    String? title,
    bool barrierDismissible = true,
    String? image,
    String? content,
    String? titleSubmit,
  }) {
    final submit = titleSubmit ?? AppLocalizations.of(context).agree;
    if (BasePlatform.isCupertino(context)) {
      return showCupertinoDialog<T>(
        context: context,
        barrierDismissible: barrierDismissible,
        builder: (ctx) => CupertinoAlertDialog(
          title: title == null ? null : Text(title),
          content: content == null ? null : Text(content),
          actions: [
            CupertinoDialogAction(
              onPressed: () {
                Navigator.of(ctx).pop();
                onSubmit?.call();
              },
              child: Text(submit),
            ),
          ],
        ),
      );
    }
    return showDialog<T>(
      barrierDismissible: barrierDismissible,
      context: context,
      builder: (BuildContext context) => CustomDialog(
        variant: CustomDialogVariant.success,
        title: title,
        image: image ?? _imgSuccess,
        content: content,
        onSubmit: onSubmit,
        titleSubmit: submit,
      ),
    );
  }

  static Future<T?> showDialogConfirm<T>(
    BuildContext context, {
    onCancel,
    onSubmit,
    String? title,
    bool barrierDismissible = true,
    bool autoPopWhenPressSubmit = true,
    String? content,
    String? titleCancel,
    String? image,
    bool hideCancel = false,
    String? titleSubmit,
  }) {
    final submit = titleSubmit ?? AppLocalizations.of(context).agree;
    final cancel =
        hideCancel ? null : (titleCancel ?? AppLocalizations.current.close);
    if (BasePlatform.isCupertino(context)) {
      return showCupertinoDialog<T>(
        context: context,
        barrierDismissible: barrierDismissible,
        builder: (ctx) => CupertinoAlertDialog(
          title: title == null ? null : Text(title),
          content: content == null ? null : Text(content),
          actions: [
            if (cancel != null)
              CupertinoDialogAction(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onCancel?.call();
                },
                child: Text(cancel),
              ),
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () {
                if (autoPopWhenPressSubmit) Navigator.of(ctx).pop();
                onSubmit?.call();
              },
              child: Text(submit),
            ),
          ],
        ),
      );
    }
    return showDialog<T>(
      barrierDismissible: barrierDismissible,
      context: context,
      builder: (BuildContext context) => CustomDialog(
        variant: CustomDialogVariant.confirm,
        title: title,
        content: content,
        autoPopWhenPressSubmit: autoPopWhenPressSubmit,
        image: image ?? _imgConfirm,
        titleSubmit: submit,
        onSubmit: onSubmit,
        onCancel: onCancel,
        titleCancel: cancel,
      ),
    );
  }

  static Future<T?> showDialogError<T>(
    BuildContext context, {
    onCancel,
    String? title,
    bool barrierDismissible = true,
    String? image,
    String? content,
    String? titleCancel,
  }) {
    final cancel = titleCancel ?? AppLocalizations.current.close;
    if (BasePlatform.isCupertino(context)) {
      return showCupertinoDialog<T>(
        context: context,
        barrierDismissible: barrierDismissible,
        builder: (ctx) => CupertinoAlertDialog(
          title: title == null ? null : Text(title),
          content: content == null ? null : Text(content),
          actions: [
            CupertinoDialogAction(
              onPressed: () {
                Navigator.of(ctx).pop();
                onCancel?.call();
              },
              child: Text(cancel),
            ),
          ],
        ),
      );
    }
    return showDialog<T>(
      barrierDismissible: barrierDismissible,
      context: context,
      builder: (BuildContext context) => CustomDialog(
        variant: CustomDialogVariant.error,
        title: title,
        content: content,
        image: image ?? _imgFail,
        onCancel: onCancel,
        titleCancel: cancel,
      ),
    );
  }

  static showDatePicker(
    context, {
    onDateTimeChanged,
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
    CupertinoDatePickerMode? mode,
  }) {
    var valueSelect = initialDate;
    firstDate = firstDate ?? DateTime(1900);
    lastDate = lastDate ?? DateTime(2100);
    initialDate = initialDate ?? DateTime.now();

    if (initialDate.isAfter(lastDate)) {
      initialDate = lastDate;
    }
    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    }
    if (!BasePlatform.isCupertino(context)) {
      material
          .showDatePicker(
            context: context,
            initialDate: initialDate,
            firstDate: firstDate,
            lastDate: lastDate,
          )
          .then((value) {
            if (value != null) onDateTimeChanged?.call(value);
          });
      return;
    }
    final tokens = AppColorTokens.of(context);
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: tokens.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        height: 420,
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: tokens.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: mode ?? CupertinoDatePickerMode.date,
                minimumDate: firstDate,
                maximumDate: lastDate,
                initialDateTime: initialDate,
                onDateTimeChanged: (value) {
                  valueSelect = value;
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: BaseButton(
                type: BaseButtonType.primary,
                title: AppLocalizations.current.done,
                width: double.infinity,
                borderRadius: 12,
                animateOnInit: false,
                onTap: () {
                  Navigator.of(context).pop();
                  onDateTimeChanged(valueSelect);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future showInfoDialog(
    context, {
    Widget? titleWidget,
    Widget? contentWidget,
  }) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        final tokens = AppColorTokens.of(context);
        return Dialog(
          backgroundColor: tokens.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (titleWidget != null) ...[
                  titleWidget,
                  const SizedBox(height: 12),
                ],
                if (contentWidget != null) contentWidget,
                const SizedBox(height: 20),
                BaseButton(
                  type: BaseButtonType.primary,
                  title: 'OK',
                  borderRadius: 12,
                  animateOnInit: false,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class OptionItem extends StatelessWidget {
  final double? width, height;
  final double? imageSize;
  final String? imageKey;
  final String? textKey;
  final Function? onTap;

  const OptionItem({
    super.key,
    this.width,
    this.height,
    this.imageSize,
    this.imageKey,
    this.textKey,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return Material(
      color: tokens.surface,
      borderRadius: BorderRadius.circular(12),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.pop(context);
          onTap?.call();
        },
        child: Container(
          width: width ?? 300.0,
          height: height ?? 60.0,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: tokens.border.withValues(alpha: 0.6)),
          ),
          child: Row(
            children: [
              if (imageKey != null)
                Container(
                  width: height ?? 60.0,
                  height: height ?? 60.0,
                  decoration: BoxDecoration(
                    color: tokens.surfaceDisabled,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(12),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Image.asset(
                    imageKey!,
                    width: imageSize ?? 24,
                    height: imageSize ?? 24,
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: textKey == null
                      ? const SizedBox.shrink()
                      : CustomTextLabel(
                          textKey,
                          fontSize: 16,
                          color: tokens.title,
                          fontWeight: FontWeight.w500,
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8, right: 12),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: tokens.hint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CustomDialog extends StatelessWidget {
  final Function? onSubmit;
  final Function? onCancel;
  final String? titleSubmit;
  final String? image;
  final Widget? contentWidget;
  final String? content;
  final String? titleCancel;
  final String? title;
  final Key? keyInputValue;
  final bool autoPopWhenPressSubmit;
  final CustomDialogVariant variant;

  const CustomDialog({
    super.key,
    this.onSubmit,
    this.titleSubmit,
    this.image,
    this.content,
    this.titleCancel,
    this.title,
    this.contentWidget,
    this.keyInputValue,
    this.onCancel,
    this.autoPopWhenPressSubmit = true,
    this.variant = CustomDialogVariant.info,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final hasSubmit = titleSubmit?.isNotEmpty ?? false;
    final hasCancel = titleCancel?.isNotEmpty ?? false;

    return Dialog(
      backgroundColor: tokens.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogHero(image: image, variant: variant, tokens: tokens),
            if (title?.isNotEmpty ?? false) ...[
              const SizedBox(height: 16),
              CustomTextLabel(
                title,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: tokens.title,
                textAlign: TextAlign.center,
              ),
            ],
            if (contentWidget != null || (content?.isNotEmpty ?? false)) ...[
              SizedBox(height: (title?.isNotEmpty ?? false) ? 8 : 16),
              contentWidget ??
                  CustomTextLabel(
                    content,
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: tokens.hint,
                    textAlign: TextAlign.center,
                    fontHeight: 1.45,
                  ),
            ],
            if (hasSubmit || hasCancel) ...[
              const SizedBox(height: 24),
              if (hasSubmit && hasCancel)
                Row(
                  children: [
                    Expanded(
                      child: BaseButton(
                        type: BaseButtonType.outline,
                        title: titleCancel,
                        borderRadius: 12,
                        animateOnInit: false,
                        onTap: () {
                          Navigator.of(context).pop();
                          onCancel?.call();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BaseButton(
                        type: variant == CustomDialogVariant.error
                            ? BaseButtonType.danger
                            : BaseButtonType.primary,
                        title: titleSubmit,
                        borderRadius: 12,
                        animateOnInit: false,
                        onTap: () => _onSubmit(context),
                      ),
                    ),
                  ],
                )
              else if (hasSubmit)
                BaseButton(
                  type: variant == CustomDialogVariant.error
                      ? BaseButtonType.danger
                      : BaseButtonType.primary,
                  title: titleSubmit,
                  width: double.infinity,
                  borderRadius: 12,
                  animateOnInit: false,
                  onTap: () => _onSubmit(context),
                )
              else
                BaseButton(
                  type: variant == CustomDialogVariant.error
                      ? BaseButtonType.outline
                      : BaseButtonType.primary,
                  title: titleCancel,
                  foregroundColor: variant == CustomDialogVariant.error
                      ? tokens.error
                      : null,
                  borderColor: variant == CustomDialogVariant.error
                      ? tokens.error
                      : null,
                  width: double.infinity,
                  borderRadius: 12,
                  animateOnInit: false,
                  onTap: () {
                    Navigator.of(context).pop();
                    onCancel?.call();
                  },
                ),
            ],
          ],
        ),
      ),
    );
  }

  void _onSubmit(BuildContext context) {
    if (keyInputValue is GlobalKey<TextFieldState>) {
      final valid =
          (keyInputValue as GlobalKey<TextFieldState>).currentState?.isValid ??
          false;
      if (!valid) return;
      Navigator.of(context).pop();
      onSubmit?.call();
      return;
    }
    if (autoPopWhenPressSubmit) {
      Navigator.of(context).pop();
    }
    onSubmit?.call();
  }
}

class _DialogHero extends StatelessWidget {
  final String? image;
  final CustomDialogVariant variant;
  final AppColorTokens tokens;

  const _DialogHero({
    required this.image,
    required this.variant,
    required this.tokens,
  });

  Color get _accent {
    switch (variant) {
      case CustomDialogVariant.success:
        return AppColors.successGreen;
      case CustomDialogVariant.error:
        return tokens.error;
      case CustomDialogVariant.confirm:
        return tokens.primary;
      case CustomDialogVariant.info:
        return tokens.secondary;
    }
  }

  IconData get _fallbackIcon {
    switch (variant) {
      case CustomDialogVariant.success:
        return Icons.check_rounded;
      case CustomDialogVariant.error:
        return Icons.close_rounded;
      case CustomDialogVariant.confirm:
        return Icons.help_outline_rounded;
      case CustomDialogVariant.info:
        return Icons.info_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accent;
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: accent.withValues(alpha: 0.12),
      ),
      alignment: Alignment.center,
      child: image?.isNotEmpty == true
          ? Image.asset(
              image!,
              height: 44,
              width: 44,
              errorBuilder: (_, __, ___) => Icon(
                _fallbackIcon,
                size: 32,
                color: accent,
              ),
            )
          : Icon(_fallbackIcon, size: 32, color: accent),
    );
  }
}

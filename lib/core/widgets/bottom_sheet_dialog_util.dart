import 'package:flutter/material.dart';
import 'package:codebase_app/gen/assets.gen.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/base_motion.dart';
import 'package:codebase_app/core/widgets/custom_text_label.dart';

class BottomSheetDialogUtil {
  static Future showBaseBottomSheetDialog(
    BuildContext context, {
    bool isScrollControlled = true,
    bool isDismissible = true,
    bool enableDrag = true,
    bool showBackButton = true,
    bool showHandle = true,
    Color? barrierColor,
    Color? backgroundColor,
    Widget? leftWidget,
    Duration transitionDuration = const Duration(milliseconds: 360),
    required WidgetBuilder builder,
  }) {
    final tokens = AppColorTokens.of(context);
    return showModalBottomSheet(
      context: context,
      barrierColor: barrierColor ?? Colors.black.withValues(alpha: 0.42),
      backgroundColor: Colors.transparent,
      isDismissible: isDismissible,
      isScrollControlled: isScrollControlled,
      enableDrag: enableDrag,
      useSafeArea: true,
      showDragHandle: false,
      builder: (sheetContext) {
        return _AnimatedBottomSheetFrame(
          backgroundColor: backgroundColor ?? tokens.surface,
          showBackButton: showBackButton,
          showHandle: showHandle,
          leftWidget: leftWidget,
          transitionDuration: transitionDuration,
          builder: builder,
        );
      },
    );
  }

  static Future showBottomSheetNotyDialog(
    BuildContext context, {
    bool isDismissible = true,
    required Widget widgetContent,
    AssetGenImage? icon,
    Color? colorIcon,
  }) {
    return showBaseBottomSheetDialog(
      context,
      isDismissible: isDismissible,
      showBackButton: false,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              widgetContent,
              if (icon != null)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: icon.image(width: 36, color: colorIcon),
                ),
            ],
          ),
        );
      },
    );
  }

  static Future showDialogSuccess(
    BuildContext context, {
    required String content,
  }) {
    final tokens = AppColorTokens.of(context);
    return showBaseBottomSheetDialog(
      context,
      showBackButton: false,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.successGreen.withValues(alpha: 0.14),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppColors.successGreen,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              CustomTextLabel(
                content,
                textAlign: TextAlign.center,
                fontWeight: FontWeight.w500,
                fontHeight: 1.45,
                fontSize: 15,
                color: tokens.title,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AnimatedBottomSheetFrame extends StatefulWidget {
  final Color backgroundColor;
  final bool showBackButton;
  final bool showHandle;
  final Widget? leftWidget;
  final Duration transitionDuration;
  final WidgetBuilder builder;

  const _AnimatedBottomSheetFrame({
    required this.backgroundColor,
    required this.showBackButton,
    required this.showHandle,
    required this.leftWidget,
    required this.transitionDuration,
    required this.builder,
  });

  @override
  State<_AnimatedBottomSheetFrame> createState() =>
      _AnimatedBottomSheetFrameState();
}

class _AnimatedBottomSheetFrameState extends State<_AnimatedBottomSheetFrame>
    with TickerProviderStateMixin {
  late final BaseMotion _shellMotion;
  late final BaseMotion _headerMotion;
  late final BaseMotion _bodyMotion;
  Animation<double>? _routeAnimation;
  bool _hapticFired = false;

  @override
  void initState() {
    super.initState();
    _shellMotion = BaseMotion(
      vsync: this,
      enterDuration: widget.transitionDuration,
      enterOffset: const Offset(0, 0.12),
      enableHaptics: true,
    );
    _headerMotion = BaseMotion(
      vsync: this,
      staggerIndex: 1,
      staggerDelayMs: 40,
      enterDuration: widget.transitionDuration,
      enterOffset: const Offset(0, -0.04),
      enableHaptics: false,
    );
    _bodyMotion = BaseMotion(
      vsync: this,
      staggerIndex: 2,
      staggerDelayMs: 50,
      enterDuration: widget.transitionDuration,
      enterOffset: const Offset(0, 0.08),
      enableHaptics: false,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animation = ModalRoute.of(context)?.animation;
    if (!identical(animation, _routeAnimation)) {
      _routeAnimation?.removeStatusListener(_onRouteStatus);
      _routeAnimation = animation;
      _routeAnimation?.addStatusListener(_onRouteStatus);
      if (_routeAnimation?.status == AnimationStatus.completed) {
        _fireHapticOnce();
      }
    }
  }

  void _onRouteStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _fireHapticOnce();
    }
    if (status == AnimationStatus.reverse) {
      _shellMotion.enterController.reverse();
      _headerMotion.enterController.reverse();
      _bodyMotion.enterController.reverse();
    }
  }

  void _fireHapticOnce() {
    if (_hapticFired) return;
    _hapticFired = true;
    _shellMotion.lightHaptic();
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    _shellMotion.dispose();
    _headerMotion.dispose();
    _bodyMotion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: _shellMotion.wrap(
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 28,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.showHandle) ...[
                const SizedBox(height: 10),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: tokens.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
              if (widget.showBackButton || widget.leftWidget != null)
                _headerMotion.wrap(
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 12, 0),
                    child: Row(
                      children: [
                        if (widget.showBackButton)
                          IconButton(
                            onPressed: () {
                              _shellMotion.selectionHaptic();
                              Navigator.of(context).maybePop();
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              size: 22,
                              color: tokens.title,
                            ),
                          )
                        else
                          const SizedBox(width: 12),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: widget.leftWidget ?? const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              _bodyMotion.wrap(widget.builder(context)),
              SizedBox(height: safeBottom > 0 ? safeBottom : 12),
            ],
          ),
        ),
      ),
    );
  }
}

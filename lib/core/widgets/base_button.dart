import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:codebase_app/core/theme/app_color_tokens.dart';
import 'package:codebase_app/core/widgets/base_motion.dart';
import 'package:codebase_app/core/widgets/base_platform.dart';
import 'package:codebase_app/core/widgets/base_progress_indicator.dart';
import 'package:codebase_app/core/widgets/custom_text_label.dart';

enum BaseButtonType {
  /// Filled primary (gradient on Material, solid on Cupertino).
  primary,

  /// Filled secondary brand color.
  secondary,

  /// Transparent fill with primary border and label.
  outline,

  /// No fill / border — primary label only.
  text,

  /// Destructive / error fill.
  danger,
}

class BaseButton extends StatefulWidget {
  final String? title;
  final BoxDecoration? decoration;
  final GestureTapCallback? onTap;
  final Widget? child;
  final BaseButtonType type;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? borderRadius;
  final Color? borderColor;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry? alignment;
  final double? width;
  final double? height;
  final bool wrapChild;
  final bool isLoading;
  final bool animateOnInit;
  final int staggerIndex;
  final int staggerDelayMs;
  final bool enableHaptics;

  const BaseButton({
    this.child,
    super.key,
    this.type = BaseButtonType.primary,
    this.decoration,
    this.onTap,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius,
    this.borderColor,
    this.margin,
    this.padding,
    this.alignment,
    this.width,
    this.height,
    this.wrapChild = false,
    this.title,
    this.isLoading = false,
    this.animateOnInit = true,
    this.staggerIndex = 0,
    this.staggerDelayMs = 70,
    this.enableHaptics = true,
  });

  @override
  State<BaseButton> createState() => BaseButtonState();
}

class BaseButtonState extends BasePlatformState<BaseButton>
    with TickerProviderStateMixin {
  late final BaseMotion _motion;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _motion = BaseMotion(
      vsync: this,
      animateOnInit: widget.animateOnInit,
      staggerIndex: widget.staggerIndex,
      staggerDelayMs: widget.staggerDelayMs,
      enableHaptics: widget.enableHaptics,
      enterOffset: const Offset(0, 0.08),
    );
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _motion.wrap(
      AnimatedScale(
        scale: _pressed ? 0.96 : 1,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: isCupertino ? buildIos(context) : buildAndroid(context),
      ),
    );
  }

  @override
  Widget buildAndroid(BuildContext context) {
    final style = _resolveStyle(tokens);
    final radius = BorderRadius.circular(widget.borderRadius ?? 10);
    return Container(
      margin: widget.margin ?? EdgeInsets.zero,
      alignment: widget.alignment,
      decoration:
          widget.decoration ??
          BoxDecoration(
            gradient: style.gradient,
            color: style.gradient == null ? style.backgroundColor : null,
            border: Border.all(color: style.borderColor),
            borderRadius: radius,
          ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: _handleTap(context),
          onHighlightChanged: (v) => setState(() => _pressed = v),
          child: Container(
            alignment: widget.wrapChild ? null : Alignment.center,
            width: widget.width,
            height: widget.height,
            padding:
                widget.padding ??
                const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            child: _content(context, style.foregroundColor),
          ),
        ),
      ),
    );
  }

  @override
  Widget buildIos(BuildContext context) {
    final style = _resolveStyle(tokens);
    final radius = BorderRadius.circular(widget.borderRadius ?? 10);
    // Let Container own fill when gradient / outline / text so Cupertino
    // doesn't paint an opaque plate over the decoration.
    final cupertinoFill =
        style.gradient == null &&
            widget.type != BaseButtonType.outline &&
            widget.type != BaseButtonType.text
        ? (widget.backgroundColor ?? style.backgroundColor ?? tokens.primary)
        : null;

    final button = GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: CupertinoButton(
        padding:
            widget.padding ??
            const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        color: cupertinoFill,
        borderRadius: radius,
        onPressed: _handleTap(context),
        child: _content(context, style.foregroundColor),
      ),
    );

    final needsShell =
        widget.decoration != null ||
        style.gradient != null ||
        widget.type == BaseButtonType.outline ||
        widget.type == BaseButtonType.text;

    return Container(
      margin: widget.margin ?? EdgeInsets.zero,
      alignment: widget.alignment,
      width: widget.width,
      decoration:
          widget.decoration ??
          (needsShell
              ? BoxDecoration(
                  gradient: style.gradient,
                  color: style.gradient == null ? style.backgroundColor : null,
                  border: Border.all(color: style.borderColor),
                  borderRadius: radius,
                )
              : null),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: button,
      ),
    );
  }

  Widget _content(BuildContext context, Color foreground) {
    if (widget.isLoading) {
      return BaseProgressIndicator(size: 18, color: foreground, strokeWidth: 2);
    }
    if (widget.title != null) {
      return CustomTextLabel(
        widget.title,
        fontWeight: FontWeight.w600,
        fontSize: 16,
        color: foreground,
      );
    }
    return widget.child ?? const SizedBox.shrink();
  }

  VoidCallback? _handleTap(BuildContext context) {
    if (widget.onTap == null || widget.isLoading) return null;
    return () {
      FocusScope.of(context).unfocus();
      _motion.lightHaptic();
      widget.onTap!.call();
    };
  }

  _ButtonVisualStyle _resolveStyle(AppColorTokens t) {
    final overrideBg = widget.backgroundColor;
    final overrideFg = widget.foregroundColor;
    final overrideBorder = widget.borderColor;

    switch (widget.type) {
      case BaseButtonType.primary:
        return _ButtonVisualStyle(
          backgroundColor: overrideBg,
          gradient: overrideBg == null ? t.primaryGradient : null,
          borderColor: overrideBorder ?? Colors.transparent,
          foregroundColor: overrideFg ?? t.onPrimary,
        );
      case BaseButtonType.secondary:
        return _ButtonVisualStyle(
          backgroundColor: overrideBg ?? t.secondary,
          borderColor: overrideBorder ?? Colors.transparent,
          foregroundColor: overrideFg ?? t.onPrimary,
        );
      case BaseButtonType.outline:
        return _ButtonVisualStyle(
          backgroundColor: overrideBg ?? Colors.transparent,
          borderColor: overrideBorder ?? t.primary,
          foregroundColor: overrideFg ?? t.primary,
        );
      case BaseButtonType.text:
        return _ButtonVisualStyle(
          backgroundColor: overrideBg ?? Colors.transparent,
          borderColor: overrideBorder ?? Colors.transparent,
          foregroundColor: overrideFg ?? t.primary,
        );
      case BaseButtonType.danger:
        return _ButtonVisualStyle(
          backgroundColor: overrideBg ?? t.error,
          borderColor: overrideBorder ?? Colors.transparent,
          foregroundColor: overrideFg ?? t.onPrimary,
        );
    }
  }
}

class _ButtonVisualStyle {
  final Color? backgroundColor;
  final LinearGradient? gradient;
  final Color borderColor;
  final Color foregroundColor;

  const _ButtonVisualStyle({
    this.backgroundColor,
    this.gradient,
    required this.borderColor,
    required this.foregroundColor,
  });
}

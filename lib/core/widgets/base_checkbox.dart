import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/base_motion.dart';
import 'package:codebase_app/core/widgets/base_platform.dart';
import 'package:codebase_app/core/widgets/custom_text_label.dart';

class BaseCheckbox extends StatefulWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final Widget? labelWidget;
  final Color? activeColor;
  final Color? checkColor;
  final Color? borderColor;
  final Color? labelColor;
  final double? labelFontSize;
  final FontWeight labelFontWeight;
  final EdgeInsetsGeometry? padding;
  final bool enabled;
  final bool animateOnInit;
  final int staggerIndex;
  final int staggerDelayMs;
  final bool enableHaptics;

  const BaseCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.labelWidget,
    this.activeColor,
    this.checkColor,
    this.borderColor,
    this.labelColor,
    this.labelFontSize,
    this.labelFontWeight = FontWeight.w600,
    this.padding,
    this.enabled = true,
    this.animateOnInit = true,
    this.staggerIndex = 0,
    this.staggerDelayMs = 70,
    this.enableHaptics = true,
  });

  @override
  State<BaseCheckbox> createState() => BaseCheckboxState();
}

class BaseCheckboxState extends BasePlatformState<BaseCheckbox>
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
      enterOffset: const Offset(0, 0.06),
    );
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  bool get _interactive => widget.enabled && widget.onChanged != null;

  void _toggle() {
    if (!_interactive) return;
    _motion.selectionHaptic();
    widget.onChanged!(!widget.value);
  }

  void _onChanged(bool? value) {
    if (!_interactive || value == null) return;
    _motion.selectionHaptic();
    widget.onChanged!(value);
  }

  @override
  Widget build(BuildContext context) {
    return _motion.wrap(
      AnimatedOpacity(
        opacity: widget.enabled ? 1 : 0.45,
        duration: const Duration(milliseconds: 160),
        child: isCupertino ? buildIos(context) : buildAndroid(context),
      ),
    );
  }

  @override
  Widget buildAndroid(BuildContext context) {
    return _labeled(
      context,
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1,
        duration: const Duration(milliseconds: 100),
        child: Checkbox(
          value: widget.value,
          onChanged: _interactive ? _onChanged : null,
          activeColor: widget.activeColor ?? tokens.primary,
          checkColor: widget.checkColor ?? tokens.onPrimary,
          side: BorderSide(
            color: widget.borderColor ?? tokens.border,
            width: 1.6,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }

  @override
  Widget buildIos(BuildContext context) {
    final active = widget.activeColor ?? tokens.primary;
    return _labeled(
      context,
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1,
        duration: const Duration(milliseconds: 100),
        child: CupertinoCheckbox(
          value: widget.value,
          onChanged: _interactive ? _onChanged : null,
          activeColor: active,
          checkColor: widget.checkColor ?? tokens.onPrimary,
          side: BorderSide(
            color: widget.borderColor ?? tokens.border,
            width: 1.6,
          ),
        ),
      ),
    );
  }

  Widget _labeled(BuildContext context, {required Widget child}) {
    final label = widget.labelWidget ??
        (widget.label != null
            ? BaseTextLabel(
                widget.label,
                fontSize: widget.labelFontSize ?? AppDimens.size_16,
                fontWeight: widget.labelFontWeight,
                color: widget.labelColor ?? tokens.hint,
              )
            : null);

    final box = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _interactive ? (_) => setState(() => _pressed = true) : null,
      onTapCancel: _interactive ? () => setState(() => _pressed = false) : null,
      onTapUp: _interactive ? (_) => setState(() => _pressed = false) : null,
      child: child,
    );

    if (label == null) {
      return Padding(
        padding: widget.padding ?? EdgeInsets.zero,
        child: box,
      );
    }

    return Padding(
      padding: widget.padding ?? EdgeInsets.zero,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          box,
          Flexible(
            child: InkWell(
              onTap: _interactive ? _toggle : null,
              borderRadius: BorderRadius.circular(8),
              splashColor: (widget.activeColor ?? tokens.primary)
                  .withValues(alpha: 0.08),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 4,
                ),
                child: label,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

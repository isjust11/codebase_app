import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/base_motion.dart';
import 'package:codebase_app/core/widgets/base_platform.dart';
import 'package:codebase_app/core/widgets/custom_text_label.dart';

class CustomDropDown extends StatefulWidget {
  final double? heightOfBox;
  final EdgeInsets margin;
  final String title;
  final String hintText;
  final List<String>? listValues;
  final int? selectedIndex;
  final Function? didSelected;
  final bool isRequired;
  final Color? titleColor;
  final Color? valueColor;
  final Color? bgColorDropdownSelect;
  final BoxBorder? border;
  final bool enabled;
  final String? errorRequired;
  final bool animateOnInit;
  final int staggerIndex;
  final int staggerDelayMs;
  final bool enableHaptics;
  final bool floatLabel;

  const CustomDropDown({
    this.heightOfBox,
    this.margin = EdgeInsets.zero,
    this.title = "",
    this.hintText = "",
    required this.listValues,
    this.selectedIndex,
    this.didSelected,
    this.isRequired = false,
    this.titleColor,
    this.valueColor,
    super.key,
    this.bgColorDropdownSelect,
    this.enabled = true,
    this.border,
    this.errorRequired,
    this.animateOnInit = true,
    this.staggerIndex = 0,
    this.staggerDelayMs = 70,
    this.enableHaptics = true,
    this.floatLabel = true,
  });

  @override
  State<StatefulWidget> createState() {
    return CustomDropDownState();
  }
}

class CustomDropDownState extends BasePlatformState<CustomDropDown>
    with TickerProviderStateMixin {
  int? selectedIndex;
  String errorText = "";
  bool _opened = false;
  bool _pressed = false;
  late final BaseMotion _motion;

  int? get _safeIndex {
    final length = widget.listValues?.length ?? 0;
    if (selectedIndex == null ||
        selectedIndex! < 0 ||
        selectedIndex! >= length) {
      return null;
    }
    return selectedIndex;
  }

  bool get _hasValue => _safeIndex != null;

  bool get _labelFloating =>
      widget.floatLabel && (_opened || _hasValue || errorText.isNotEmpty);

  String get _floatLabelText {
    if (widget.title.isNotEmpty) return widget.title;
    return widget.hintText;
  }

  bool get _showFloatingChrome =>
      widget.floatLabel && _floatLabelText.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _syncIndex(widget.selectedIndex);
    _motion = BaseMotion(
      vsync: this,
      animateOnInit: widget.animateOnInit,
      staggerIndex: widget.staggerIndex,
      staggerDelayMs: widget.staggerDelayMs,
      enableHaptics: widget.enableHaptics,
      withOpen: true,
      withFloat: widget.floatLabel,
      withPulse: true,
      floatInitial: _labelFloating ? 1 : 0,
    );
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant CustomDropDown oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncIndex(widget.selectedIndex);
  }

  void _syncIndex(int? index) {
    final length = widget.listValues?.length ?? 0;
    selectedIndex = (index != null && index >= 0 && index < length)
        ? index
        : null;
  }

  void _syncFloat() {
    if (!widget.floatLabel) return;
    _motion.setFloating(_labelFloating);
  }

  void _setOpened(bool opened) {
    if (_opened == opened) return;
    setState(() => _opened = opened);
    _motion.setOpened(opened);
    _syncFloat();
  }

  bool get isValid => _validate();

  bool _validate() {
    String error = "";
    if (widget.isRequired == true && selectedIndex == null) {
      error = widget.errorRequired ?? "dropdown.error_required";
    }
    setState(() {
      errorText = error;
    });
    if (error.isNotEmpty) {
      _motion.shake();
    }
    _syncFloat();
    return error.isEmpty;
  }

  void _select(int index) {
    setState(() {
      selectedIndex = index;
      errorText = "";
    });
    _motion.pulseSelect();
    _syncFloat();
    widget.didSelected?.call(index);
  }

  Future<void> _openMenu(BuildContext context) async {
    final values = widget.listValues ?? const <String>[];
    if (!widget.enabled || values.isEmpty) return;
    _setOpened(true);
    try {
      if (isCupertino) {
        await _openCupertinoPicker(context);
      } else {
        await _openMaterialSheet(context);
      }
    } finally {
      if (mounted) _setOpened(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasError = errorText.isNotEmpty;
    return _motion.wrapBuilder((context) {
      final openT = _motion.openValue;
      final pulse = _motion.pulseEase;
      final borderColor = hasError
          ? tokens.error
          : _opened
          ? tokens.borderFocus
          : tokens.border;
      final borderWidth = hasError || _opened ? 1.5 : 1.0;
      return Container(
        margin: widget.margin,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_showFloatingChrome && widget.title.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  style: TextStyle(
                    color: _opened
                        ? tokens.primary
                        : (widget.titleColor ?? tokens.title),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  child: Text(
                    widget.isRequired ? '${widget.title} *' : widget.title,
                  ),
                ),
              ),
            AnimatedScale(
              scale: _pressed
                  ? 0.98
                  : (_opened ? 1.01 : 1.0) + (0.015 * (1 - pulse)),
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              child: Padding(
                padding: EdgeInsets.only(top: _showFloatingChrome ? 8 : 0),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                      height:
                          widget.heightOfBox ?? (_showFloatingChrome ? 48 : 45),
                      decoration: BoxDecoration(
                        color: widget.enabled
                            ? (widget.bgColorDropdownSelect ?? tokens.surface)
                            : tokens.surfaceDisabled,
                        borderRadius: BorderRadius.circular(8),
                        border:
                            widget.border ??
                            Border.all(
                              width: borderWidth,
                              color: Color.lerp(
                                borderColor,
                                tokens.borderFocus,
                                openT,
                              )!,
                            ),
                        boxShadow: [
                          if (hasError)
                            BoxShadow(
                              color: tokens.error.withValues(alpha: 0.18),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            )
                          else if (_opened)
                            BoxShadow(
                              color: tokens.borderFocus.withValues(alpha: 0.22),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          if (pulse < 1)
                            BoxShadow(
                              color: tokens.primary.withValues(
                                alpha: 0.18 * (1 - pulse),
                              ),
                              blurRadius: 10 * (1 - pulse),
                              spreadRadius: 1 * (1 - pulse),
                            ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _openMenu(context),
                          onHighlightChanged: (v) {
                            if (_pressed == v) return;
                            setState(() => _pressed = v);
                          },
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: 12,
                              right: 10,
                              top: _showFloatingChrome && _labelFloating
                                  ? 10
                                  : 0,
                            ),
                            child: Row(
                              children: [
                                Expanded(child: _valueLabel(context)),
                                _chevron(context),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_showFloatingChrome) _buildFloatLabel(tokens),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              child: hasError
                  ? Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: ErrorTextWidget(errorText: errorText),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    });
  }

  Widget _valueLabel(BuildContext context) {
    final index = _safeIndex;
    final values = widget.listValues ?? const <String>[];
    final text = index == null
        ? (_showFloatingChrome && !_labelFloating ? '' : widget.hintText)
        : values[index];
    final isHint = index == null;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.25),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: CustomTextLabel(
        text,
        key: ValueKey('dd-$index-$text'),
        color: isHint ? tokens.hint : (widget.valueColor ?? tokens.title),
        fontSize: 14,
        maxLines: 1,
      ),
    );
  }

  Widget _chevron(BuildContext context) {
    final turns = _motion.openTurns;
    final icon = Icon(
      isCupertino
          ? CupertinoIcons.chevron_down
          : Icons.keyboard_arrow_down_rounded,
      size: 20,
      color: _opened
          ? tokens.primary
          : (widget.enabled ? tokens.hint : tokens.border),
    );
    if (turns == null) return icon;
    return RotationTransition(turns: turns, child: icon);
  }

  Widget _buildFloatLabel(AppColorTokens tokens) {
    final t = _motion.floatValue;
    const restingTop = 14.0;
    const floatingTop = -7.0;
    final labelTop = restingTop + (floatingTop - restingTop) * t;
    final fontSize = 14.0 + (11.0 - 14.0) * t;
    final fieldBg = widget.enabled
        ? (widget.bgColorDropdownSelect ?? tokens.surface)
        : tokens.surfaceDisabled;
    final color = Color.lerp(
      tokens.hint,
      errorText.isNotEmpty
          ? tokens.error
          : _opened
          ? tokens.primary
          : tokens.hint,
      t,
    )!;
    return Positioned(
      left: 10,
      top: labelTop,
      child: IgnorePointer(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 4 + 2 * t),
          color: Color.lerp(fieldBg.withValues(alpha: 0), fieldBg, t),
          child: Text(
            _floatLabelText,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
              color: color,
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openMaterialSheet(BuildContext context) async {
    final values = widget.listValues ?? const <String>[];
    final selected = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _DropdownSheet(
          title: _floatLabelText.isNotEmpty ? _floatLabelText : widget.hintText,
          values: values,
          selectedIndex: _safeIndex,
          tokens: tokens,
        );
      },
    );
    if (selected != null) _select(selected);
  }

  Future<void> _openCupertinoPicker(BuildContext context) async {
    final values = widget.listValues ?? const <String>[];
    if (values.isEmpty) return;
    var pending = _safeIndex ?? 0;

    await showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) {
        return Container(
          height: 280,
          decoration: BoxDecoration(
            color: CupertinoColors.systemBackground.resolveFrom(popupContext),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.pop(popupContext),
                    child: const Text('Hủy'),
                  ),
                  CupertinoButton(
                    onPressed: () {
                      _select(pending);
                      Navigator.pop(popupContext);
                    },
                    child: const Text('Xong'),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoPicker(
                  scrollController: FixedExtentScrollController(
                    initialItem: pending,
                  ),
                  itemExtent: 36,
                  onSelectedItemChanged: (index) {
                    pending = index;
                    _motion.selectionHaptic();
                  },
                  children: [
                    for (final value in values)
                      Center(
                        child: Text(
                          value,
                          style: TextStyle(
                            color: widget.valueColor ?? tokens.title,
                            fontSize: 16,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DropdownSheet extends StatelessWidget {
  final String title;
  final List<String> values;
  final int? selectedIndex;
  final AppColorTokens tokens;

  const _DropdownSheet({
    required this.title,
    required this.values,
    required this.selectedIndex,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        decoration: BoxDecoration(
          color: tokens.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: tokens.title,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: tokens.hint),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: values.length,
                itemBuilder: (context, index) {
                  final selected = index == selectedIndex;
                  return BaseEnter(
                    staggerIndex: index,
                    staggerDelayMs: 40,
                    begin: const Offset(0, 0.08),
                    child: ListTile(
                      title: Text(
                        values[index],
                        style: TextStyle(
                          color: selected ? tokens.primary : tokens.title,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                      trailing: selected
                          ? Icon(Icons.check_rounded, color: tokens.primary)
                          : null,
                      onTap: () => Navigator.pop(context, index),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

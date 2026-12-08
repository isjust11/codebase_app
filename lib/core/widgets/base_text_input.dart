import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/base_motion.dart';
import 'package:codebase_app/core/widgets/base_platform.dart';
import 'package:codebase_app/core/widgets/base_progress_indicator.dart';
import 'package:codebase_app/core/widgets/custom_text_label.dart';
import 'package:codebase_app/core/utils/common.dart';
import 'package:intl/intl.dart';

typedef CustomTextFieldValidator<T> = String? Function(String value);

class CustomTextInput extends StatefulWidget {
  final ValueChanged<String>? onSubmitted;
  final TextInputType keyboardType;
  final String title;
  final TextStyle? titleStyle;
  final int maxLines;
  final TextInputAction? textInputAction;
  final Function? getTextFieldValue;
  final int minLines;
  final bool obscureText;
  final String hintText;
  final EdgeInsets? margin;
  final EdgeInsets? padding;
  final initData;
  final double? width;
  final double? heightTextInput;
  final double? fontSize;
  final TextEditingController? textController;

  final FontWeight? fontWeight;
  final TextAlign? align;
  final bool enabled;
  final Color? colorBgTextField;
  final Color? colorBgTextFieldDisable;
  final bool formatNumber;
  final Color colorText;
  final int maxLength;
  final bool formatPercent;
  final bool formatDecimal;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final bool isPasswordTF;
  final bool isRequired;
  final bool formatCurrency;
  final CustomTextFieldValidator? validator;
  final Function? onTapTextField;
  final bool autoFocus;
  final Color? hintTextColor;
  final double? hintTextFontSize;
  final FontWeight? hintTextFontWeight;
  final BorderRadius? borderRadius;

  /// Shows a trailing spinner and softens the field while busy.
  final bool isLoading;

  /// Plays a one-shot slide-in when the field first mounts.
  final bool animateOnInit;

  /// Floats [title] (or [hintText]) on focus / when text is present.
  final bool floatLabel;

  /// Shows an animated clear (X) button when the field has text.
  final bool showClearButton;

  /// Delay enter animation by `staggerIndex * staggerDelayMs` (form stagger).
  final int staggerIndex;

  /// Milliseconds between staggered fields.
  final int staggerDelayMs;

  /// Light haptic on error shake (mobile).
  final bool enableHaptics;

  const CustomTextInput({
    super.key,
    this.getTextFieldValue,
    this.onSubmitted,
    this.keyboardType = TextInputType.text,
    this.title = "",
    this.maxLines = 1,
    this.textInputAction,
    this.minLines = 1,
    this.obscureText = false,
    this.hintText = "",
    this.margin,
    this.padding,
    this.initData,
    this.titleStyle,
    this.width,
    this.heightTextInput,
    this.textController,
    this.fontWeight,
    this.align,
    this.enabled = true,
    this.colorText = Colors.black,
    this.maxLength = TextField.noMaxLength,
    this.formatPercent = false,
    this.formatDecimal = false,
    this.suffixIcon,
    this.prefixIcon,
    this.isPasswordTF = false,
    this.isRequired = false,
    this.colorBgTextField,
    this.colorBgTextFieldDisable,
    this.formatCurrency = false,
    this.formatNumber = false,
    this.validator,
    this.onTapTextField,
    this.autoFocus = false,
    this.fontSize,
    this.hintTextFontSize,
    this.hintTextColor,
    this.hintTextFontWeight,
    this.borderRadius,
    this.isLoading = false,
    this.animateOnInit = true,
    this.floatLabel = true,
    this.showClearButton = true,
    this.staggerIndex = 0,
    this.staggerDelayMs = 70,
    this.enableHaptics = true,
  });

  @override
  State<StatefulWidget> createState() {
    return TextFieldState();
  }
}

class TextFieldState extends BasePlatformState<CustomTextInput>
    with TickerProviderStateMixin {
  bool _showText = true;
  bool _focused = false;
  bool _hasText = false;
  late List<TextInputFormatter> inputFormatters;
  String errorText = '';
  late TextEditingController textController;
  late FocusNode _focusNode;
  late BaseMotion _motion;
  late AnimationController _floatController;

  bool get _editable => widget.enabled && !widget.isLoading;

  bool get _labelFloating =>
      widget.floatLabel && (_focused || _hasText || errorText.isNotEmpty);

  String get _floatLabelText {
    if (widget.title.isNotEmpty) return widget.title;
    return widget.hintText;
  }

  bool get _showFloatingChrome =>
      widget.floatLabel && _floatLabelText.isNotEmpty;

  bool get _canClear =>
      widget.showClearButton &&
      _hasText &&
      _editable &&
      !widget.isPasswordTF &&
      !widget.isLoading &&
      widget.suffixIcon == null;

  @override
  void initState() {
    super.initState();
    textController = widget.textController ?? TextEditingController();
    _hasText = textController.text.isNotEmpty;
    textController.addListener(_onControllerChanged);
    _focusNode = FocusNode()..addListener(_onFocusChanged);

    _motion = BaseMotion(
      vsync: this,
      animateOnInit: widget.animateOnInit,
      staggerIndex: widget.staggerIndex,
      staggerDelayMs: widget.staggerDelayMs,
      enableHaptics: widget.enableHaptics,
      enterOffset: const Offset(-0.06, 0),
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: _labelFloating ? 1 : 0,
    );

    if (widget.initData != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        textController.text = widget.formatCurrency
            ? Common.formatPrice(widget.initData, showPrefix: false)
            : widget.initData.toString();
      });
    }
    if (widget.formatNumber || widget.formatCurrency || widget.formatPercent) {
      inputFormatters = [
        NumericTextFormatter(widget.formatCurrency, widget.formatPercent),
      ];
    } else if (widget.formatDecimal) {
      inputFormatters = [DecimalTextInputFormatter(decimalRange: 5)];
    } else {
      inputFormatters = [];
    }
  }

  void _onControllerChanged() {
    final next = textController.text.isNotEmpty;
    if (next == _hasText) return;
    setState(() => _hasText = next);
    _syncFloat();
  }

  void _onFocusChanged() {
    final next = _focusNode.hasFocus;
    if (next == _focused) return;
    setState(() => _focused = next);
    _syncFloat();
  }

  void _syncFloat() {
    if (!widget.floatLabel) return;
    if (_labelFloating) {
      _floatController.forward();
    } else {
      _floatController.reverse();
    }
  }

  @override
  void dispose() {
    textController.removeListener(_onControllerChanged);
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    _motion.dispose();
    _floatController.dispose();
    if (widget.textController == null) textController.dispose();
    super.dispose();
  }

  /// Plays the horizontal error shake. Also runs when [isValid] fails.
  void shake({String? message}) {
    if (message != null) {
      setState(() => errorText = message);
    }
    _motion.shake();
    _syncFloat();
  }

  void _clearText() {
    textController.clear();
    _onChanged('');
    _motion.selectionHaptic();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final hasError = errorText.isNotEmpty;
    return _motion.wrap(
      AnimatedBuilder(
        animation: _floatController,
        builder: (context, _) {
          final borderColor = hasError
              ? tokens.error
              : _focused || widget.isLoading
              ? tokens.borderFocus
              : tokens.border;
          final borderWidth = hasError || _focused || widget.isLoading
              ? 1.5
              : 1.0;
          return AnimatedScale(
            scale: _focused ? 1.01 : 1.0,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            alignment: Alignment.centerLeft,
            child: Container(
              width: widget.width ?? double.infinity,
              margin: widget.margin ?? EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_showFloatingChrome && widget.title.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style: TextStyle(
                          color: _focused
                              ? tokens.primary
                              : (widget.titleStyle?.color ?? tokens.hint),
                          fontSize: _focused
                              ? (widget.titleStyle?.fontSize ?? 16) - 1
                              : (widget.titleStyle?.fontSize ?? 16),
                          fontWeight:
                              widget.titleStyle?.fontWeight ?? FontWeight.w400,
                        ),
                        child: Text(widget.title),
                      ),
                    ),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: widget.isLoading ? 0.72 : 1,
                    child: Padding(
                      // Room so floated label sits on the border, not over it.
                      padding: EdgeInsets.only(
                        top: _showFloatingChrome ? 8 : 0,
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            height:
                                widget.heightTextInput ??
                                (_showFloatingChrome ? 48 : null),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _editable
                                  ? (widget.colorBgTextField ?? tokens.surface)
                                  : (widget.colorBgTextFieldDisable ??
                                        tokens.surfaceDisabled),
                              borderRadius:
                                  widget.borderRadius ??
                                  BorderRadius.circular(
                                    widget.enabled ? 10 : 0,
                                  ),
                              border: Border.all(
                                color: borderColor,
                                width: borderWidth,
                              ),
                              boxShadow: _focused && !hasError
                                  ? [
                                      BoxShadow(
                                        color: tokens.borderFocus.withValues(
                                          alpha: 0.22,
                                        ),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Stack(
                              children: [
                                _buildEditor(context),
                                if (widget.onTapTextField != null)
                                  Positioned.fill(
                                    child: InkWell(
                                      onTap: () {
                                        if (_editable) {
                                          widget.onTapTextField?.call();
                                        }
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (_showFloatingChrome)
                            _buildFloatLabel(
                              tokens,
                              fieldBg: _editable
                                  ? (widget.colorBgTextField ?? tokens.surface)
                                  : (widget.colorBgTextFieldDisable ??
                                        tokens.surfaceDisabled),
                            ),
                        ],
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: hasError
                        ? Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: ErrorTextWidget(errorText: errorText),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFloatLabel(AppColorTokens tokens, {required Color fieldBg}) {
    final t = _floatController.value;
    final hasPrefix = widget.prefixIcon != null;
    // Rest beside text (after prefix); float to left-top, aligned with icon column.
    const restingTop = 14.0;
    const floatingTop = -7.0;
    final restingLeft = hasPrefix
        ? AppDimens.size_12 + AppDimens.size_35
        : 10.0;
    final floatingLeft = hasPrefix ? AppDimens.size_12 : 10.0;
    final labelTop = restingTop + (floatingTop - restingTop) * t;
    final labelLeft = restingLeft + (floatingLeft - restingLeft) * t;
    final fontSize = 14.0 + (11.0 - 14.0) * t;
    final color = Color.lerp(
      widget.hintTextColor ?? tokens.hint,
      errorText.isNotEmpty
          ? tokens.error
          : _focused
          ? tokens.primary
          : tokens.hint,
      t,
    )!;
    return Positioned(
      left: labelLeft,
      top: labelTop,
      child: IgnorePointer(
        child: Container(
          // Notch: only the label width covers the border segment.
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

  Widget _buildEditor(BuildContext context) {
    if (isCupertino) return _cupertinoField(context);
    return _materialField(context);
  }

  String? get _effectiveHint {
    if (_showFloatingChrome) {
      // Label acts as hint until it floats; keep empty while resting.
      if (!_labelFloating) return null;
      if (widget.title.isNotEmpty && widget.hintText.isNotEmpty) {
        return widget.hintText;
      }
      return null;
    }
    return widget.hintText;
  }

  Widget _materialField(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return TextField(
      focusNode: _focusNode,
      inputFormatters: inputFormatters,
      maxLength: widget.maxLength,
      cursorColor: tokens.title,
      autofocus: widget.autoFocus,
      enabled: _editable,
      readOnly: widget.isLoading,
      textAlign: widget.align ?? TextAlign.start,
      textAlignVertical: TextAlignVertical.center,
      style: TextStyle(
        color: widget.colorText,
        fontSize: widget.fontSize ?? AppDimens.size_14,
        fontWeight: widget.fontWeight ?? FontWeight.w600,
      ),
      decoration: InputDecoration(
        counterText: "",
        suffixIcon: _suffix(context),
        prefixIcon: widget.prefixIcon == null
            ? null
            : Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.size_12,
                ),
                child: widget.prefixIcon,
              ),
        focusColor: tokens.surface,
        border: InputBorder.none,
        suffixIconConstraints: const BoxConstraints(
          maxHeight: AppDimens.size_35,
          minWidth: AppDimens.size_35,
        ),
        prefixIconConstraints: widget.prefixIcon == null
            ? null
            : const BoxConstraints(
                maxHeight: AppDimens.size_35,
                minWidth: AppDimens.size_35,
              ),
        disabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        enabledBorder: InputBorder.none,
        hintStyle: TextStyle(
          color: widget.hintTextColor ?? tokens.hint,
          fontWeight: widget.hintTextFontWeight ?? FontWeight.w400,
          fontSize: widget.hintTextFontSize ?? 14,
        ),
        hintText: _effectiveHint,
        isDense: true,
        contentPadding:
            widget.padding ??
            const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      ),
      controller: textController,
      obscureText: widget.isPasswordTF == true ? _showText : widget.obscureText,
      keyboardType: widget.formatCurrency
          ? TextInputType.number
          : widget.keyboardType,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: () => FocusScope.of(context).nextFocus(),
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      onChanged: _onChanged,
    );
  }

  Widget _cupertinoField(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return CupertinoTextField(
      focusNode: _focusNode,
      controller: textController,
      placeholder: _effectiveHint,
      enabled: _editable,
      readOnly: widget.isLoading,
      autofocus: widget.autoFocus,
      obscureText: widget.isPasswordTF == true ? _showText : widget.obscureText,
      textAlign: widget.align ?? TextAlign.start,
      maxLength: widget.maxLength > 0 ? widget.maxLength : null,
      maxLines: widget.obscureText || widget.isPasswordTF == true
          ? 1
          : widget.maxLines,
      minLines: widget.minLines,
      keyboardType: widget.formatCurrency
          ? TextInputType.number
          : widget.keyboardType,
      textInputAction: widget.textInputAction,
      inputFormatters: inputFormatters,
      padding:
          widget.padding ??
          const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      style: TextStyle(
        color: widget.colorText,
        fontSize: widget.fontSize ?? AppDimens.size_14,
        fontWeight: widget.fontWeight ?? FontWeight.w600,
      ),
      placeholderStyle: TextStyle(
        color: widget.hintTextColor ?? tokens.hint,
        fontWeight: widget.hintTextFontWeight ?? FontWeight.w400,
        fontSize: widget.hintTextFontSize ?? 14,
      ),
      prefix: widget.prefixIcon == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: AppDimens.size_12),
              child: widget.prefixIcon,
            ),
      suffix: _suffix(context),
      decoration: const BoxDecoration(),
      onSubmitted: widget.onSubmitted,
      onEditingComplete: () => FocusScope.of(context).nextFocus(),
      onChanged: _onChanged,
    );
  }

  Widget? _suffix(BuildContext context) {
    if (widget.isLoading) {
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: BaseProgressIndicator(
          size: 18,
          color: AppColorTokens.of(context).primary,
          strokeWidth: 2,
        ),
      );
    }
    if (widget.isPasswordTF) {
      return _passwordToggle(
        isCupertino ? CupertinoIcons.eye : Icons.visibility,
        isCupertino ? CupertinoIcons.eye_slash : Icons.visibility_off,
      );
    }
    if (_canClear) {
      return AnimatedScale(
        scale: _hasText ? 1 : 0.4,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        child: AnimatedOpacity(
          opacity: _hasText ? 1 : 0,
          duration: const Duration(milliseconds: 160),
          child: IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            icon: Icon(
              isCupertino ? CupertinoIcons.clear_circled_solid : Icons.cancel,
              size: 18,
              color: AppColorTokens.of(context).hint,
            ),
            onPressed: _clearText,
          ),
        ),
      );
    }
    return widget.suffixIcon;
  }

  Widget _passwordToggle(IconData hidden, IconData visible) {
    return IconButton(
      icon: Icon(!_showText ? hidden : visible, color: Colors.grey),
      onPressed: _editable
          ? () => setState(() => _showText = !_showText)
          : null,
    );
  }

  void _onChanged(String text) {
    _validate(shakeOnError: false);
    widget.getTextFieldValue?.call(text.trim());
  }

  String getText(DateTime dateTime) {
    return Common.datetimeToSting(dateTime);
  }

  bool get isValid => _validate(shakeOnError: true);

  String get value => textController.text.trim();

  bool _validate({bool shakeOnError = false}) {
    if (widget.validator == null) return true;
    final text = textController.text.trim();
    final validate = widget.validator!.call(text);
    final nextError = validate ?? '';
    final shouldShake = shakeOnError && nextError.isNotEmpty;
    setState(() => errorText = nextError);
    if (shouldShake) {
      shake();
    }
    return nextError.isEmpty;
  }
}

class NumericTextFormatter extends TextInputFormatter {
  final bool isFormatCurrency;
  final bool isFormatPercent;

  NumericTextFormatter(this.isFormatCurrency, this.isFormatPercent);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    } else if (newValue.text.compareTo(oldValue.text) != 0) {
      if (oldValue.text == '0' && newValue.text == '00') {
        return oldValue;
      }

      if (oldValue.text.length < newValue.text.length) {
        String s = newValue.text.substring(
          newValue.selection.baseOffset - 1,
          newValue.selection.baseOffset,
        );
        if (!RegExp("^[0-9]").hasMatch(s)) return oldValue;
      }

      if (isFormatPercent) {
        if ((oldValue.text == "100" && newValue.text.length > 3) ||
            '.'.allMatches(newValue.text).length > 1 ||
            double.parse(newValue.text) > 100 ||
            newValue.text[0] == "." ||
            (newValue.text.length > 1 &&
                newValue.text[0] == "0" &&
                newValue.text[1] != ".") ||
            newValue.text.split(".").length > 1 &&
                newValue.text.split(".")[1].length > 2) {
          return oldValue;
        } else {
          return newValue;
        }
      }

      final int selectionIndexFromTheRight =
          newValue.text.length - newValue.selection.end;
      final f = isFormatCurrency ? NumberFormat("#,###") : NumberFormat('#');
      final number = int.parse(
        newValue.text.replaceAll(f.symbols.GROUP_SEP, ''),
      );
      final newString = f.format(number);
      return TextEditingValue(
        text: newString,
        selection: TextSelection.collapsed(
          offset: newString.length - selectionIndexFromTheRight,
        ),
      );
    } else {
      return oldValue;
    }
  }
}

class DecimalTextInputFormatter extends TextInputFormatter {
  DecimalTextInputFormatter({required this.decimalRange})
    : assert(decimalRange > 0);

  final int decimalRange;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    TextSelection newSelection = newValue.selection;
    String truncated = newValue.text;

    if (newValue.text.contains(' ')) {
      return TextEditingValue(
        text: oldValue.text,
        selection: oldValue.selection,
        composing: TextRange.empty,
      );
    }

    if (oldValue.text == '0') {
      truncated = newValue.text.replaceFirst('0', '');
      if (!RegExp("^[0-9]").hasMatch(truncated)) {
        truncated = newValue.text;
      } else {
        newSelection = newValue.selection.copyWith(
          baseOffset: 1,
          extentOffset: 1,
        );
      }
      return TextEditingValue(
        text: truncated,
        selection: newSelection,
        composing: TextRange.empty,
      );
    }

    if (truncated.length > oldValue.text.length &&
        newValue.text.substring(0, 1) == '0' &&
        oldValue.text.length > 1) {
      if (!(newValue.text.length > 2 &&
          newValue.text.substring(0, 2) == '0.')) {
        truncated = oldValue.text;
        newSelection = oldValue.selection;
        return TextEditingValue(
          text: truncated,
          selection: newSelection,
          composing: TextRange.empty,
        );
      }
    }

    String value = newValue.text;
    if (value.contains(".") &&
        value.substring(value.indexOf(".") + 1).length > decimalRange) {
      truncated = oldValue.text;
      newSelection = oldValue.selection;
    } else if (value == ".") {
      truncated = "0.";

      newSelection = newValue.selection.copyWith(
        baseOffset: math.min(truncated.length, truncated.length + 1),
        extentOffset: math.min(truncated.length, truncated.length + 1),
      );
    }

    return TextEditingValue(
      text: truncated,
      selection: newSelection,
      composing: TextRange.empty,
    );
  }
}

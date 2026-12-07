import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/base_platform.dart';
import 'package:codebase_app/core/widgets/custom_text_label.dart';

class BaseButton extends BasePlatformWidget {
  final String? title;
  final BoxDecoration? decoration;
  final GestureTapCallback? onTap;
  final Widget? child;
  final Color? backgroundColor;
  final double? borderRadius;
  final Color? borderColor;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry? alignment;
  final double? width;
  final double? height;
  final bool wrapChild;

  const BaseButton({
    this.child,
    super.key,
    this.decoration,
    this.onTap,
    this.backgroundColor,
    this.borderRadius,
    this.borderColor = Colors.transparent,
    this.margin,
    this.padding,
    this.alignment,
    this.width,
    this.height,
    this.wrapChild = false,
    this.title,
  });

  @override
  Widget buildAndroid(BuildContext context) {
    BorderRadius? borderRadiusInWell = BorderRadius.circular(0);
    if (borderRadius != null) {
      borderRadiusInWell = BorderRadius.circular(borderRadius!);
    }
    return Container(
      margin: margin ?? EdgeInsets.zero,
      alignment: alignment,
      decoration:
          decoration ??
          BoxDecoration(
            gradient: backgroundColor == null ? AppColors.baseColorGradient : null,
            color: backgroundColor ?? Colors.white,
            border: Border.all(color: borderColor!),
            borderRadius: BorderRadius.circular(borderRadius ?? 10),
          ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: borderRadiusInWell,
          onTap: _handleTap(context),
          child: Container(
            alignment: wrapChild ? null : Alignment.center,
            width: width,
            height: height,
            padding: padding ?? const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            child: _label(),
          ),
        ),
      ),
    );
  }

  @override
  Widget buildIos(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius ?? 10);
    final button = CupertinoButton(
      padding: padding ?? const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      color: backgroundColor ?? AppColors.baseColor,
      borderRadius: radius,
      onPressed: _handleTap(context),
      child: _label(),
    );
    return Container(
      margin: margin ?? EdgeInsets.zero,
      alignment: alignment,
      width: width,
      decoration: decoration,
      child: SizedBox(width: width, height: height, child: button),
    );
  }

  VoidCallback? _handleTap(BuildContext context) {
    if (onTap == null) return null;
    return () {
      FocusScope.of(context).unfocus();
      onTap!.call();
    };
  }

  Widget _label() {
    if (title != null) {
      return CustomTextLabel(
        title,
        fontWeight: FontWeight.w600,
        fontSize: 16,
        color: AppColors.white,
      );
    }
    return child ?? const SizedBox.shrink();
  }
}

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/base_motion.dart';
import 'package:codebase_app/core/widgets/base_platform.dart';
import 'package:codebase_app/core/widgets/base_progress_indicator.dart';
import 'package:codebase_app/core/widgets/custom_text_label.dart';

enum LoadingType {
  /// Cupertino / Material progress from [BaseProgressIndicator].
  system,
  waveDots,
  inkDrop,
  twistingDots,
  threeRotatingDots,
  staggeredDotsWave,
  fourRotatingDots,
  fallingDot,
  discreteCircle,
  threeArchedCircle,
  bouncingBall,
  flickr,
  hexagonDots,
  beat,
  twoRotatingArc,
  horizontalRotatingDots,
  newtonCradle,
  stretchedDots,
  halfTriangleDot,
  dotsTriangle,
}

class LoadingTemplate extends StatelessWidget {
  final String? message;
  final bool showMessage;
  final LoadingType loadingType;
  final Color? backgroundColor;
  final Color? indicatorColor;
  final Color? cardColor;
  final double? size;

  /// Full-screen dimmed barrier that blocks interaction.
  final bool overlay;

  /// Frosted glass on the barrier (overlay only).
  final bool blurBarrier;

  final bool animateOnInit;

  const LoadingTemplate({
    super.key,
    this.message,
    this.showMessage = true,
    this.loadingType = LoadingType.system,
    this.backgroundColor,
    this.indicatorColor,
    this.cardColor,
    this.size,
    this.overlay = true,
    this.blurBarrier = true,
    this.animateOnInit = true,
  });

  /// Compact spinner for lists / inline slots (no barrier).
  const LoadingTemplate.inline({
    super.key,
    this.message,
    this.showMessage = false,
    this.loadingType = LoadingType.system,
    this.indicatorColor,
    this.cardColor,
    this.size,
    this.animateOnInit = true,
  })  : overlay = false,
        blurBarrier = false,
        backgroundColor = null;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final card = _LoadingCard(
      tokens: tokens,
      message: message,
      showMessage: showMessage,
      loadingType: loadingType,
      indicatorColor: indicatorColor,
      cardColor: cardColor,
      size: size,
      animateOnInit: animateOnInit,
    );

    if (!overlay) {
      return card;
    }

    final barrierColor =
        backgroundColor ?? Colors.black.withValues(alpha: 0.28);

    Widget barrier = ColoredBox(
      color: barrierColor,
      child: Center(child: card),
    );

    if (blurBarrier) {
      barrier = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: barrier,
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: SizedBox.expand(
        child: AbsorbPointer(child: barrier),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  final AppColorTokens tokens;
  final String? message;
  final bool showMessage;
  final LoadingType loadingType;
  final Color? indicatorColor;
  final Color? cardColor;
  final double? size;
  final bool animateOnInit;

  const _LoadingCard({
    required this.tokens,
    required this.message,
    required this.showMessage,
    required this.loadingType,
    required this.indicatorColor,
    required this.cardColor,
    required this.size,
    required this.animateOnInit,
  });

  @override
  Widget build(BuildContext context) {
    final label = message ??
        (showMessage ? AppLocalizations.of(context).loading : null);
    final accent = indicatorColor ?? tokens.primary;
    final surface = cardColor ?? tokens.surface.withValues(alpha: 0.96);
    final isCupertino = BasePlatform.isCupertino(context);

    return BaseEnter(
      animateOnInit: animateOnInit,
      begin: const Offset(0, 0.04),
      child: Container(
        constraints: const BoxConstraints(minWidth: 108),
        padding: EdgeInsets.symmetric(
          horizontal: label != null ? AppDimens.size_24 : AppDimens.size_20,
          vertical: label != null ? AppDimens.size_20 : AppDimens.size_18,
        ),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(isCupertino ? 16 : 18),
          border: Border.all(
            color: tokens.border.withValues(alpha: 0.45),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LoadingIndicator(
              type: loadingType,
              color: accent,
              secondaryColor: tokens.secondary,
              size: size ?? AppDimens.size_36,
            ),
            if (label != null) ...[
              const SizedBox(height: AppDimens.size_14),
              CustomTextLabel(
                label,
                fontSize: AppDimens.size_14,
                fontWeight: FontWeight.w600,
                color: tokens.title,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LoadingIndicator extends StatelessWidget {
  final LoadingType type;
  final Color color;
  final Color secondaryColor;
  final double size;

  const _LoadingIndicator({
    required this.type,
    required this.color,
    required this.secondaryColor,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case LoadingType.system:
        return BaseProgressIndicator(size: size, color: color);
      case LoadingType.waveDots:
        return LoadingAnimationWidget.waveDots(color: color, size: size);
      case LoadingType.inkDrop:
        return LoadingAnimationWidget.inkDrop(color: color, size: size);
      case LoadingType.twistingDots:
        return LoadingAnimationWidget.twistingDots(
          leftDotColor: color,
          rightDotColor: secondaryColor,
          size: size,
        );
      case LoadingType.threeRotatingDots:
        return LoadingAnimationWidget.threeRotatingDots(
          color: color,
          size: size,
        );
      case LoadingType.staggeredDotsWave:
        return LoadingAnimationWidget.staggeredDotsWave(
          color: color,
          size: size,
        );
      case LoadingType.fourRotatingDots:
        return LoadingAnimationWidget.fourRotatingDots(
          color: color,
          size: size,
        );
      case LoadingType.fallingDot:
        return LoadingAnimationWidget.fallingDot(color: color, size: size);
      case LoadingType.discreteCircle:
        return LoadingAnimationWidget.discreteCircle(color: color, size: size);
      case LoadingType.threeArchedCircle:
        return LoadingAnimationWidget.threeArchedCircle(
          color: color,
          size: size,
        );
      case LoadingType.bouncingBall:
        return LoadingAnimationWidget.bouncingBall(color: color, size: size);
      case LoadingType.flickr:
        return LoadingAnimationWidget.flickr(
          leftDotColor: color,
          rightDotColor: secondaryColor,
          size: size,
        );
      case LoadingType.hexagonDots:
        return LoadingAnimationWidget.hexagonDots(color: color, size: size);
      case LoadingType.beat:
        return LoadingAnimationWidget.beat(color: color, size: size);
      case LoadingType.twoRotatingArc:
        return LoadingAnimationWidget.twoRotatingArc(color: color, size: size);
      case LoadingType.horizontalRotatingDots:
        return LoadingAnimationWidget.horizontalRotatingDots(
          color: color,
          size: size,
        );
      case LoadingType.newtonCradle:
        return LoadingAnimationWidget.newtonCradle(color: color, size: size);
      case LoadingType.stretchedDots:
        return LoadingAnimationWidget.stretchedDots(color: color, size: size);
      case LoadingType.halfTriangleDot:
        return LoadingAnimationWidget.halfTriangleDot(
          color: color,
          size: size,
        );
      case LoadingType.dotsTriangle:
        return LoadingAnimationWidget.dotsTriangle(color: color, size: size);
    }
  }
}

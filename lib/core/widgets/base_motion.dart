import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shared motion for base widgets: enter, shake, optional open/float/pulse.
class BaseMotion {
  BaseMotion({
    required TickerProvider vsync,
    this.animateOnInit = true,
    this.staggerIndex = 0,
    this.staggerDelayMs = 70,
    this.enableHaptics = true,
    this.enterOffset = const Offset(-0.05, 0),
    this.withOpen = false,
    this.withFloat = false,
    this.withPulse = false,
    double floatInitial = 0,
    Duration? enterDuration,
    Duration? shakeDuration,
  }) : enterController = AnimationController(
         vsync: vsync,
         duration: enterDuration ?? const Duration(milliseconds: 420),
       ),
       shakeController = AnimationController(
         vsync: vsync,
         duration: shakeDuration ?? const Duration(milliseconds: 480),
       ),
       openController = withOpen
           ? AnimationController(
               vsync: vsync,
               duration: const Duration(milliseconds: 220),
             )
           : null,
       floatController = withFloat
           ? AnimationController(
               vsync: vsync,
               duration: const Duration(milliseconds: 200),
               value: floatInitial.clamp(0.0, 1.0),
             )
           : null,
       pulseController = withPulse
           ? AnimationController(
               vsync: vsync,
               duration: const Duration(milliseconds: 280),
             )
           : null {
    enterSlide = Tween<Offset>(begin: enterOffset, end: Offset.zero).animate(
      CurvedAnimation(parent: enterController, curve: Curves.easeOutCubic),
    );
    enterFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: enterController, curve: Curves.easeOut),
    );
    shakeOffset = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8, end: -6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -6, end: 6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 6, end: -3), weight: 1.5),
      TweenSequenceItem(tween: Tween(begin: -3, end: 0), weight: 1.5),
    ]).animate(CurvedAnimation(parent: shakeController, curve: Curves.easeOut));

    if (openController != null) {
      openTurns = Tween<double>(begin: 0, end: 0.5).animate(openController!);
    }

    if (animateOnInit) {
      final delay = staggerIndex * staggerDelayMs;
      if (delay <= 0) {
        enterController.forward();
      } else {
        Future.delayed(Duration(milliseconds: delay), () {
          if (_disposed) return;
          enterController.forward();
        });
      }
    } else {
      enterController.value = 1;
    }
  }

  bool _disposed = false;
  final bool animateOnInit;
  final int staggerIndex;
  final int staggerDelayMs;
  final bool enableHaptics;
  final Offset enterOffset;
  final bool withOpen;
  final bool withFloat;
  final bool withPulse;

  final AnimationController enterController;
  final AnimationController shakeController;
  final AnimationController? openController;
  final AnimationController? floatController;
  final AnimationController? pulseController;

  late final Animation<Offset> enterSlide;
  late final Animation<double> enterFade;
  late final Animation<double> shakeOffset;
  Animation<double>? openTurns;

  double get openValue => openController?.value ?? 0;
  double get floatValue => floatController?.value ?? 0;
  double get pulseValue => pulseController?.value ?? 1;

  /// Ease-out progress of select pulse (1 = idle).
  double get pulseEase =>
      pulseController == null
          ? 1
          : Curves.easeOut.transform(pulseController!.value);

  Listenable get listenable {
    final items = <Listenable>[enterController, shakeController];
    if (openController != null) items.add(openController!);
    if (floatController != null) items.add(floatController!);
    if (pulseController != null) items.add(pulseController!);
    return Listenable.merge(items);
  }

  void shake({bool haptic = true}) {
    if (enableHaptics && haptic) {
      HapticFeedback.mediumImpact();
    }
    shakeController.forward(from: 0);
  }

  void selectionHaptic() {
    if (enableHaptics) {
      HapticFeedback.selectionClick();
    }
  }

  void lightHaptic() {
    if (enableHaptics) {
      HapticFeedback.lightImpact();
    }
  }

  /// Expand/collapse (dropdown open, chevron).
  void setOpened(bool opened, {bool haptic = true}) {
    final controller = openController;
    if (controller == null) return;
    if (opened) {
      controller.forward();
      if (haptic) lightHaptic();
    } else {
      controller.reverse();
    }
  }

  /// Float label up/down (0..1).
  void setFloating(bool floating) {
    final controller = floatController;
    if (controller == null) return;
    if (floating) {
      controller.forward();
    } else {
      controller.reverse();
    }
  }

  /// Brief highlight pulse after selecting a value.
  void pulseSelect({bool haptic = true}) {
    final controller = pulseController;
    if (controller == null) return;
    if (haptic) selectionHaptic();
    controller.forward(from: 0);
  }

  Widget wrap(Widget child) {
    return wrapBuilder((_) => child);
  }

  /// Like [wrap], but rebuilds [builder] on every motion tick (open/float/pulse).
  Widget wrapBuilder(Widget Function(BuildContext context) builder) {
    return AnimatedBuilder(
      animation: listenable,
      builder: (context, _) {
        return FadeTransition(
          opacity: enterFade,
          child: SlideTransition(
            position: enterSlide,
            child: Transform.translate(
              offset: Offset(shakeOffset.value, 0),
              child: builder(context),
            ),
          ),
        );
      },
    );
  }

  void dispose() {
    _disposed = true;
    enterController.dispose();
    shakeController.dispose();
    openController?.dispose();
    floatController?.dispose();
    pulseController?.dispose();
  }
}

/// One-shot fade + slide for simple stateless surfaces (empty / error).
class BaseEnter extends StatefulWidget {
  final Widget child;
  final bool animateOnInit;
  final int staggerIndex;
  final int staggerDelayMs;
  final Offset begin;

  const BaseEnter({
    super.key,
    required this.child,
    this.animateOnInit = true,
    this.staggerIndex = 0,
    this.staggerDelayMs = 70,
    this.begin = const Offset(0, 0.06),
  });

  @override
  State<BaseEnter> createState() => _BaseEnterState();
}

class _BaseEnterState extends State<BaseEnter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _slide = Tween<Offset>(begin: widget.begin, end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    if (!widget.animateOnInit) {
      _controller.value = 1;
      return;
    }
    final delay = widget.staggerIndex * widget.staggerDelayMs;
    if (delay <= 0) {
      _controller.forward();
    } else {
      Future.delayed(Duration(milliseconds: delay), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

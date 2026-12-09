import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:codebase_app/blocs/base_bloc/base.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart'
    show AppLocalizations;
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/base_motion.dart';
import 'package:codebase_app/core/widgets/custom_text_label.dart';

enum BaseSnackBarType { success, error, info }

class BaseSnackBar {
  const BaseSnackBar._();

  static void show(
    BuildContext context,
    String message, {
    BaseSnackBarType type = BaseSnackBarType.info,
    Duration duration = const Duration(milliseconds: 1600),
    bool enableHaptics = true,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      build(
        context,
        message,
        type: type,
        duration: duration,
        enableHaptics: enableHaptics,
      ),
    );
  }

  static void success(BuildContext context, String message) {
    show(context, message, type: BaseSnackBarType.success);
  }

  static void error(BuildContext context, String message) {
    show(context, message, type: BaseSnackBarType.error);
  }

  static void info(BuildContext context, String message) {
    show(context, message, type: BaseSnackBarType.info);
  }

  static SnackBar build(
    BuildContext context,
    String message, {
    BaseSnackBarType type = BaseSnackBarType.info,
    Duration duration = const Duration(milliseconds: 1600),
    double? fontSize,
    Color? textColor,
    bool enableHaptics = true,
  }) {
    final tokens = AppColorTokens.of(context);
    final accent = switch (type) {
      BaseSnackBarType.success => AppColors.successGreen,
      BaseSnackBarType.error => tokens.error,
      BaseSnackBarType.info => tokens.primary,
    };
    final icon = switch (type) {
      BaseSnackBarType.success => Icons.check_circle_rounded,
      BaseSnackBarType.error => Icons.error_rounded,
      BaseSnackBarType.info => Icons.info_rounded,
    };

    return SnackBar(
      content: _BaseSnackBarBody(
        type: type,
        enableHaptics: enableHaptics,
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: AppDimens.size_10,
            horizontal: AppDimens.size_8,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accent.withValues(alpha: 0.92),
                accent.withValues(alpha: 0.78),
                accent.withValues(alpha: 0.62),
              ],
            ),
            borderRadius: BorderRadius.circular(AppDimens.size_16),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.28),
                blurRadius: AppDimens.size_10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(AppDimens.size_8),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: AppDimens.size_12),
              Expanded(
                child: BaseTextLabel(
                  message,
                  fontSize: fontSize ?? AppDimens.size_14,
                  color: textColor ?? AppColors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(AppDimens.size_20),
      elevation: 0,
      backgroundColor: Colors.transparent,
      duration: duration,
    );
  }
}

class _BaseSnackBarBody extends StatefulWidget {
  final Widget child;
  final BaseSnackBarType type;
  final bool enableHaptics;

  const _BaseSnackBarBody({
    required this.child,
    required this.type,
    required this.enableHaptics,
  });

  @override
  State<_BaseSnackBarBody> createState() => _BaseSnackBarBodyState();
}

class _BaseSnackBarBodyState extends State<_BaseSnackBarBody>
    with TickerProviderStateMixin {
  late final BaseMotion _motion;

  @override
  void initState() {
    super.initState();
    _motion = BaseMotion(
      vsync: this,
      animateOnInit: true,
      enableHaptics: widget.enableHaptics,
      enterOffset: const Offset(0, 0.35),
      enterDuration: const Duration(milliseconds: 380),
      withPulse: widget.type == BaseSnackBarType.success,
    );
    _motion.enterController.addStatusListener(_onEnterStatus);
    if (widget.enableHaptics) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.type == BaseSnackBarType.error) {
          _motion.selectionHaptic();
        } else {
          _motion.lightHaptic();
        }
      });
    }
  }

  void _onEnterStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    if (widget.type == BaseSnackBarType.error) {
      _motion.shake(haptic: widget.enableHaptics);
    } else if (widget.type == BaseSnackBarType.success) {
      _motion.pulseSelect(haptic: false);
    }
  }

  @override
  void dispose() {
    _motion.enterController.removeStatusListener(_onEnterStatus);
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _motion.wrap(widget.child);
  }
}

class CustomSnackBar<T extends Cubit<BaseState>> extends StatelessWidget {
  final double? fontSize;
  final Color? textColor;

  const CustomSnackBar({super.key, this.fontSize, this.textColor});

  @override
  Widget build(BuildContext context) {
    return BlocListener<T, BaseState>(
      child: const SizedBox.shrink(),
      listener: (context, state) {
        if (state is LoadingState) return;

        final String message;
        final BaseSnackBarType type;
        if (state is LoadedState) {
          message = state.data?.message ?? AppLocalizations.current.success;
          type = BaseSnackBarType.success;
        } else if (state is ErrorState) {
          message = state.message;
          type = BaseSnackBarType.error;
        } else {
          return;
        }

        BaseSnackBar.show(context, message, type: type);
      },
    );
  }
}

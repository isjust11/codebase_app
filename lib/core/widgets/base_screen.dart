import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:codebase_app/blocs/user_interaction_cubit.dart';
import 'package:codebase_app/domain/data/enums/enums.dart';
import 'package:codebase_app/gen/assets.gen.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/base_appbar.dart';
import 'package:codebase_app/core/widgets/custom_text_label.dart';
import 'package:scale_size/scale_size.dart';

class BaseScreen extends StatefulWidget {
  static double toolbarHeight = kToolbarHeight;

  final Widget? body;
  final dynamic title;
  final Widget? customAppBar;
  final Function? onBackPress;
  final List<Widget>? rightWidgets;
  final Widget? stateWidget;
  final Widget? messageNotify;
  final Widget? floatingButton;
  final Widget? bottomNavigationBar;
  final InteractionTarget? interactionTarget;
  final String? interactionId;
  final bool hiddenIconBack;

  /// When null, uses [AppColorTokens.onPrimary] on the default app bar title.
  final Color? colorTitle;
  final bool hideAppBar;

  /// When null, derived from the current theme brightness.
  final SystemUiOverlayStyle? systemUiOverlayStyle;

  /// When null, uses [AppColorTokens.surface].
  final Color? colorBg;

  /// Legacy app-bar wallpaper behind the scaffold. Off by default.
  final bool showAppBarBackground;

  final bool resizeToAvoidBottomInset;
  final bool enableHaptics;

  const BaseScreen({
    super.key,
    this.body,
    this.title = '',
    this.customAppBar,
    this.onBackPress,
    this.rightWidgets,
    this.hiddenIconBack = false,
    this.colorTitle,
    this.stateWidget,
    this.hideAppBar = false,
    this.messageNotify,
    this.floatingButton,
    this.colorBg,
    this.systemUiOverlayStyle,
    this.bottomNavigationBar,
    this.interactionTarget,
    this.interactionId,
    this.showAppBarBackground = false,
    this.resizeToAvoidBottomInset = true,
    this.enableHaptics = true,
  });

  @override
  State<BaseScreen> createState() => _BaseScreenState();
}

class _BaseScreenState extends State<BaseScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _handleInteraction(
        context,
        widget.interactionTarget,
        widget.interactionId,
      );
    });
  }

  @override
  void didUpdateWidget(covariant BaseScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.interactionTarget != widget.interactionTarget ||
        oldWidget.interactionId != widget.interactionId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _handleInteraction(
          context,
          widget.interactionTarget,
          widget.interactionId,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final bg = widget.colorBg ?? tokens.surface;
    final overlayStyle =
        widget.systemUiOverlayStyle ?? _overlayStyleFor(context, bg);

    final PreferredSizeWidget? appBar = widget.hideAppBar
        ? null
        : (widget.customAppBar is PreferredSizeWidget
              ? widget.customAppBar as PreferredSizeWidget
              : _buildAppBar(context, tokens));

    final scaffold = Scaffold(
      appBar: appBar,
      backgroundColor: bg,
      resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        // StackFit.expand: login/auth pass messageNotify: SizedBox.shrink()
        // as a non-positioned child; without expand the stack collapses to 0.
        child: Stack(
          fit: StackFit.expand,
          children: [
            widget.body ?? const SizedBox.shrink(),
            if (widget.stateWidget != null) widget.stateWidget!,
            if (widget.messageNotify != null) widget.messageNotify!,
          ],
        ),
      ),
      floatingActionButton: widget.floatingButton,
      bottomNavigationBar: widget.bottomNavigationBar,
    );

    final content = widget.showAppBarBackground
        ? Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Assets.images.appBarBackground.image(
                  width: 1.width,
                  height: BaseScreen.toolbarHeight + 1.top,
                  fit: BoxFit.fill,
                ),
              ),
              scaffold,
            ],
          )
        : scaffold;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: content,
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    AppColorTokens tokens,
  ) {
    final titleColor = widget.colorTitle ?? tokens.onPrimary;
    final Widget? customTitle = widget.title is Widget
        ? widget.title as Widget
        : (widget.colorTitle != null
              ? BaseTextLabel(
                  widget.title?.toString(),
                  maxLines: 2,
                  fontWeight: FontWeight.w700,
                  fontSize: AppDimens.size_14,
                  textAlign: TextAlign.center,
                  color: titleColor,
                )
              : null);

    return BaseAppBar(
      title: widget.title is Widget ? null : widget.title?.toString(),
      customTitle: customTitle,
      showBackButton: !widget.hiddenIconBack,
      actions: widget.rightWidgets,
      enableHaptics: widget.enableHaptics,
      onBackTap: () {
        if (widget.onBackPress != null) {
          widget.onBackPress!();
        } else {
          Navigator.of(context).maybePop();
        }
      },
    );
  }

  SystemUiOverlayStyle _overlayStyleFor(BuildContext context, Color bg) {
    final brightness = ThemeData.estimateBrightnessForColor(bg);
    final isDarkBg = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDarkBg ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDarkBg ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: bg,
      systemNavigationBarIconBrightness: isDarkBg
          ? Brightness.light
          : Brightness.dark,
    );
  }

  void _handleInteraction(
    BuildContext context,
    InteractionTarget? interactionTarget,
    String? interactionId,
  ) {
    if (interactionTarget == InteractionTarget.article ||
        interactionTarget == InteractionTarget.herbal ||
        interactionTarget == InteractionTarget.folkMedicine ||
        interactionTarget == InteractionTarget.author) {
      _processGetStatsInteraction(context, interactionTarget!, interactionId);
      _processAutoIncrementView(context, interactionTarget, interactionId);
      _processGetStatusInteraction(context, interactionTarget, interactionId);
    }
  }

  void _processGetStatusInteraction(
    BuildContext context,
    InteractionTarget interactionTarget,
    String? interactionId,
  ) {
    context.read<UserInteractionCubit>().getStatus(
      targetType: interactionTarget.value,
      targetId: interactionId,
    );
  }

  void _processGetStatsInteraction(
    BuildContext context,
    InteractionTarget interactionTarget,
    String? interactionId,
  ) {
    context.read<UserInteractionCubit>().getStats(
      targetType: interactionTarget.value,
      targetId: interactionId,
    );
  }

  void _processAutoIncrementView(
    BuildContext context,
    InteractionTarget interactionTarget,
    String? interactionId,
  ) {
    context.read<UserInteractionCubit>().view(
      targetType: interactionTarget.value,
      targetId: interactionId,
    );
  }
}

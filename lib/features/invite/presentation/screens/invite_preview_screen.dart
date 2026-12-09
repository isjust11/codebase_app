import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:codebase_app/app/di/injection.dart';
import 'package:codebase_app/app/router/app_router.dart';
import 'package:codebase_app/core/network/api_constant.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/widget.dart';
import 'package:codebase_app/features/invite/data/models/invite_template_model.dart';
import 'package:codebase_app/features/invite/presentation/cubit/invite_cubit.dart';
import 'package:codebase_app/features/invite/presentation/widgets/invite_web_preview.dart';

enum InvitePreviewKind { template, event }

class InvitePreviewArgs {
  final InvitePreviewKind kind;
  final String title;
  final String? templateSlug;
  final String? inviteSlug;
  final String? eventId;
  final InviteTemplateModel? template;
  final Map<String, dynamic>? livePayload;

  const InvitePreviewArgs.template({
    required this.title,
    required String this.templateSlug,
    this.template,
  })  : kind = InvitePreviewKind.template,
        inviteSlug = null,
        eventId = null,
        livePayload = null;

  const InvitePreviewArgs.event({
    required this.title,
    this.inviteSlug,
    this.eventId,
    this.templateSlug,
    this.livePayload,
  })  : kind = InvitePreviewKind.event,
        template = null;
}

class InvitePreviewScreen extends StatelessWidget {
  final InvitePreviewArgs args;

  const InvitePreviewScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final url = _resolveUrl();
    final useLive = args.livePayload != null &&
        (args.inviteSlug == null || args.inviteSlug!.isEmpty);

    final showFrame = InviteWebPreview.shouldShowPhoneFrame(context);
    return BaseScreen(
      colorBg: tokens.surface,
      customAppBar: BaseAppBar(title: args.title),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              // Phone: full-bleed WebView (device *is* the frame).
              // Tablet+: keep inset so decorative phone chrome has room.
              padding: showFrame
                  ? const EdgeInsets.fromLTRB(16, 8, 16, 8)
                  : EdgeInsets.zero,
              child: useLive
                  ? InviteWebPreview.live(livePayload: args.livePayload!)
                  : InviteWebPreview.url(url: url!),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: BaseButton(
                      type: BaseButtonType.outline,
                      title: 'Đóng',
                      animateOnInit: false,
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                  if (args.kind == InvitePreviewKind.template &&
                      args.template != null) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: BaseButton(
                        type: BaseButtonType.primary,
                        title: 'Dùng mẫu này',
                        animateOnInit: false,
                        onTap: () => _useTemplate(context, args.template!),
                      ),
                    ),
                  ],
                  if (args.eventId != null && args.eventId!.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: BaseButton(
                        type: BaseButtonType.outline,
                        title: 'Khách RSVP',
                        animateOnInit: false,
                        onTap: () => context.push(
                          AppRoutes.inviteGuestsPath(args.eventId!),
                          extra: {'title': args.title},
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: BaseButton(
                        type: BaseButtonType.primary,
                        title: 'Sửa',
                        animateOnInit: false,
                        onTap: () => context.push(
                          AppRoutes.inviteEditorPath(args.eventId!),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _resolveUrl() {
    if (args.inviteSlug != null && args.inviteSlug!.isNotEmpty) {
      return ApiConstant.inviteUrl(args.inviteSlug!);
    }
    if (args.templateSlug != null && args.templateSlug!.isNotEmpty) {
      return ApiConstant.templateDemoUrl(args.templateSlug!);
    }
    return ApiConstant.livePreviewUrl;
  }

  Future<void> _useTemplate(
    BuildContext context,
    InviteTemplateModel template,
  ) async {
    final cubit = getIt<InviteCubit>();
    final event = await cubit.createFromTemplate(template);
    if (!context.mounted) return;
    if (event == null) {
      BaseSnackBar.error(
        context,
        cubit.state.createError ?? 'Không tạo được sự kiện',
      );
      return;
    }
    BaseSnackBar.success(context, 'Đã tạo sự kiện từ mẫu');
    context.pushReplacement(AppRoutes.inviteEditorPath(event.id));
  }
}

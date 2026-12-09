import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:codebase_app/app/di/injection.dart';
import 'package:codebase_app/app/router/app_router.dart';
import 'package:codebase_app/core/network/api_constant.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/widget.dart';
import 'package:codebase_app/features/invite/data/models/invite_template_model.dart';
import 'package:codebase_app/features/invite/presentation/cubit/invite_cubit.dart';
import 'package:codebase_app/features/invite/presentation/cubit/invite_state.dart';
import 'package:codebase_app/features/invite/presentation/screens/invite_preview_screen.dart';

class InviteCatalogScreen extends StatelessWidget {
  const InviteCatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<InviteCubit>()..loadCatalog(),
      child: const _InviteCatalogView(),
    );
  }
}

class _InviteCatalogView extends StatefulWidget {
  const _InviteCatalogView();

  @override
  State<_InviteCatalogView> createState() => _InviteCatalogViewState();
}

class _InviteCatalogViewState extends State<_InviteCatalogView> {
  String? _typeFilter;

  static const _filters = <(String?, String)>[
    (null, 'Tất cả'),
    ('WEDDING', 'Cưới'),
    ('EVENT', 'Sự kiện'),
    ('BIRTHDAY', 'Sinh nhật'),
    ('OTHER', 'Khác'),
  ];

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return BaseScreen(
      colorBg: tokens.surface,
      customAppBar: BaseAppBar(title: 'Chọn mẫu thiệp'),
      body: BlocConsumer<InviteCubit, InviteState>(
        listenWhen: (prev, curr) =>
            prev.creating != curr.creating ||
            prev.createError != curr.createError ||
            prev.createdEvent != curr.createdEvent,
        listener: (context, state) {
          if (state.createError != null && !state.creating) {
            BaseSnackBar.error(context, state.createError!);
          }
          if (state.createdEvent != null && !state.creating) {
            final eventId = state.createdEvent!.id;
            BaseSnackBar.success(context, 'Đã tạo sự kiện từ mẫu');
            context.read<InviteCubit>().clearCreatedEvent();
            context.pushReplacement(AppRoutes.inviteEditorPath(eventId));
          }
        },
        builder: (context, state) {
          return Stack(
            children: [
              Column(
                children: [
                  _buildFilters(tokens),
                  Expanded(child: _buildBody(context, state, tokens)),
                ],
              ),
              if (state.creating)
                const Positioned.fill(child: LoadingTemplate()),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilters(AppColorTokens tokens) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: _filters.map((item) {
          final selected = _typeFilter == item.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: BaseTextLabel(
                item.$2,
                fontSize: 12,
                color: selected ? tokens.onPrimary : tokens.title,
              ),
              selected: selected,
              onSelected: (_) {
                setState(() => _typeFilter = item.$1);
                context.read<InviteCubit>().loadCatalog(type: item.$1);
              },
              selectedColor: tokens.primary,
              backgroundColor: tokens.surfaceDisabled,
              checkmarkColor: tokens.onPrimary,
              side: BorderSide(
                color: selected
                    ? tokens.primary
                    : tokens.border.withValues(alpha: 0.45),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    InviteState state,
    AppColorTokens tokens,
  ) {
    if (state.catalogStatus == InviteLoadStatus.loading ||
        state.catalogStatus == InviteLoadStatus.initial) {
      return const LoadingTemplate();
    }
    if (state.catalogStatus == InviteLoadStatus.failure) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BaseTextLabel(
                state.catalogError ?? 'Không tải được danh sách mẫu',
                color: tokens.error,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              BaseButton(
                type: BaseButtonType.primary,
                title: 'Thử lại',
                animateOnInit: false,
                onTap: () =>
                    context.read<InviteCubit>().loadCatalog(type: _typeFilter),
              ),
            ],
          ),
        ),
      );
    }
    if (state.templates.isEmpty) {
      return Center(
        child: BaseTextLabel('Chưa có mẫu thiệp nào', color: tokens.hint),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: state.templates.length,
      itemBuilder: (context, index) {
        final template = state.templates[index];
        return _TemplateCard(
          template: template,
          onPreview: () => context.push(
            AppRoutes.invitePreview,
            extra: InvitePreviewArgs.template(
              title: template.name,
              templateSlug: template.slug,
              template: template,
            ),
          ),
          onUse: () => _confirmUseTemplate(context, template),
        );
      },
    );
  }

  Future<void> _confirmUseTemplate(
    BuildContext context,
    InviteTemplateModel template,
  ) async {
    final controller = TextEditingController(text: template.name);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final tokens = AppColorTokens.of(ctx);
        return AlertDialog(
          backgroundColor: tokens.surface,
          title: BaseTextLabel(
            'Tạo sự kiện',
            fontWeight: FontWeight.w700,
            color: tokens.title,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BaseTextLabel(
                'Dùng mẫu “${template.name}”',
                color: tokens.hint,
                fontSize: 13,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  labelText: 'Tên sự kiện',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Huỷ'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Tạo'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      await context.read<InviteCubit>().createFromTemplate(
        template,
        title: controller.text,
      );
    }
    controller.dispose();
  }
}

class _TemplateCard extends StatelessWidget {
  final InviteTemplateModel template;
  final VoidCallback onUse;
  final VoidCallback onPreview;

  const _TemplateCard({
    required this.template,
    required this.onUse,
    required this.onPreview,
  });

  String? _resolveUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    return '${ApiConstant.storageHost}$url';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final thumb = _resolveUrl(template.thumbnailUrl);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPreview,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.border.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(15),
                      ),
                      child: thumb == null
                          ? ColoredBox(
                              color: tokens.surfaceDisabled,
                              child: Icon(
                                Icons.image_outlined,
                                color: tokens.hint,
                                size: 36,
                              ),
                            )
                          : BaseNetworkImage(url: thumb, fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Material(
                        color: tokens.surface.withValues(alpha: 0.92),
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: 'Xem thử',
                          onPressed: onPreview,
                          icon: Icon(
                            Icons.visibility_outlined,
                            color: tokens.primary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: BaseTextLabel(
                        template.typeLabel,
                        fontSize: 11,
                        color: tokens.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    BaseTextLabel(
                      template.name,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: tokens.title,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 8),
                    BaseButton(
                      type: BaseButtonType.primary,
                      title: 'Dùng mẫu',
                      borderRadius: 10,
                      height: 36,
                      animateOnInit: false,
                      onTap: onUse,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

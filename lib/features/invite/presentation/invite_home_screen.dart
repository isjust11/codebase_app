import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:codebase_app/app/di/injection.dart';
import 'package:codebase_app/app/router/app_router.dart';
import 'package:codebase_app/core/network/api_constant.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/widget.dart';
import 'package:codebase_app/features/invite/data/models/invite_event_model.dart';
import 'package:codebase_app/features/invite/presentation/cubit/invite_cubit.dart';
import 'package:codebase_app/features/invite/presentation/cubit/invite_state.dart';
import 'package:codebase_app/features/invite/presentation/screens/invite_preview_screen.dart';

class InviteHomeScreen extends StatelessWidget {
  const InviteHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<InviteCubit>()..loadMyEvents(refresh: true),
      child: const _InviteHomeView(),
    );
  }
}

class _InviteHomeView extends StatelessWidget {
  const _InviteHomeView();

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return BaseScreen(
      colorBg: tokens.surface,
      customAppBar: BaseAppBar(
        title: 'Thiệp',
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.inviteCatalog),
            icon: Icon(Icons.grid_view_rounded, color: tokens.onPrimary),
            tooltip: 'Mẫu thiệp',
          ),
        ],
      ),
      body: BlocBuilder<InviteCubit, InviteState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () =>
                context.read<InviteCubit>().loadMyEvents(refresh: true),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(child: _HeroCta(tokens: tokens)),
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverToBoxAdapter(
                    child: BaseTextLabel(
                      'Thiệp của tôi',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: tokens.title,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                ..._eventSlivers(context, state, tokens),
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _eventSlivers(
    BuildContext context,
    InviteState state,
    AppColorTokens tokens,
  ) {
    if (state.eventsStatus == InviteLoadStatus.loading ||
        state.eventsStatus == InviteLoadStatus.initial) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: LoadingTemplate(),
        ),
      ];
    }
    if (state.eventsStatus == InviteLoadStatus.failure) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BaseTextLabel(
                  state.eventsError ?? 'Không tải được danh sách thiệp',
                  color: tokens.error,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                BaseButton(
                  type: BaseButtonType.primary,
                  title: 'Thử lại',
                  animateOnInit: false,
                  onTap: () =>
                      context.read<InviteCubit>().loadMyEvents(refresh: true),
                ),
              ],
            ),
          ),
        ),
      ];
    }
    if (state.events.isEmpty) {
      return [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(child: _EmptyEvents(tokens: tokens)),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverList.separated(
          itemCount: state.events.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final event = state.events[index];
            return _EventCard(
              event: event,
              onOpen: () => context.pushInviteEditor(event.id),
              onPreview: () => context.push(
                AppRoutes.invitePreview,
                extra: InvitePreviewArgs.event(
                  title: event.title,
                  inviteSlug: event.isPublished ? event.slug : null,
                  eventId: event.id,
                  templateSlug: event.template?.slug,
                  livePayload: event.isPublished
                      ? null
                      : {
                          'templateId':
                              event.template?.slug ?? 'wedding-basic',
                          'title': event.title,
                          'slug': event.slug ?? 'preview',
                          'data': event.eventData ?? {},
                        },
                ),
              ),
              onGuests: () => context.push(
                AppRoutes.inviteGuestsPath(event.id),
                extra: {'title': event.title},
              ),
              onDelete: () => _confirmDelete(context, event),
            );
          },
        ),
      ),
    ];
  }

  Future<void> _confirmDelete(
    BuildContext context,
    InviteEventModel event,
  ) async {
    CustomDialogUtil.showDialogConfirm(
      context,
      title: 'Xoá thiệp?',
      content: 'Xoá “${event.title}”? Hành động này không hoàn tác.',
      titleSubmit: 'Xoá',
      onSubmit: () async {
        final ok = await context.read<InviteCubit>().deleteEvent(event.id);
        if (context.mounted) {
          if (ok) {
            BaseSnackBar.success(context, 'Đã xoá thiệp');
          } else {
            BaseSnackBar.error(context, 'Không xoá được thiệp');
          }
        }
      },
    );
  }
}

class _HeroCta extends StatelessWidget {
  final AppColorTokens tokens;
  const _HeroCta({required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: BaseEnter(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: tokens.primaryGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BaseTextLabel(
                'Tạo thiệp EventLab',
                color: tokens.onPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
              const SizedBox(height: 8),
              BaseTextLabel(
                'Chọn mẫu, điền nội dung và chia sẻ link mời.',
                color: tokens.onPrimary.withValues(alpha: 0.9),
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
              const SizedBox(height: 16),
              BaseButton(
                type: BaseButtonType.outline,
                backgroundColor: tokens.onPrimary,
                borderColor: tokens.onPrimary,
                foregroundColor: tokens.primary,
                title: 'Tạo thiệp mới',
                borderRadius: 12,
                animateOnInit: false,
                onTap: () => context.push(AppRoutes.inviteCatalog),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyEvents extends StatelessWidget {
  final AppColorTokens tokens;
  const _EmptyEvents({required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.border.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Icon(Icons.mail_outline_rounded, size: 40, color: tokens.hint),
          const SizedBox(height: 12),
          BaseTextLabel(
            'Chưa có thiệp nào',
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: tokens.title,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          BaseTextLabel(
            'Bắt đầu bằng cách chọn một mẫu thiệp.',
            fontSize: 13,
            color: tokens.hint,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          BaseButton(
            type: BaseButtonType.outline,
            title: 'Chọn mẫu thiệp',
            borderRadius: 12,
            animateOnInit: false,
            onTap: () => context.push(AppRoutes.inviteCatalog),
          ),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final InviteEventModel event;
  final VoidCallback onOpen;
  final VoidCallback onPreview;
  final VoidCallback onGuests;
  final VoidCallback onDelete;

  const _EventCard({
    required this.event,
    required this.onOpen,
    required this.onPreview,
    required this.onGuests,
    required this.onDelete,
  });

  String? _resolveUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    return '${ApiConstant.storageHost}$url';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final thumb = _resolveUrl(event.thumbnail);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.border.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 96,
                height: 96,
                child: ClipRRect(
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(15),
                  ),
                  child: thumb == null
                      ? ColoredBox(
                          color: tokens.surfaceDisabled,
                          child: Icon(Icons.mail_outline, color: tokens.hint),
                        )
                      : BaseNetworkImage(url: thumb, fit: BoxFit.cover),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseTextLabel(
                        event.title,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: tokens.title,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: event.isPublished
                              ? tokens.primary.withValues(alpha: 0.12)
                              : tokens.surfaceDisabled,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: BaseTextLabel(
                          event.statusLabel,
                          fontSize: 11,
                          color:
                              event.isPublished ? tokens.primary : tokens.hint,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (event.template?.name != null) ...[
                        const SizedBox(height: 6),
                        BaseTextLabel(
                          'Mẫu: ${event.template!.name}',
                          fontSize: 12,
                          color: tokens.hint,
                          maxLines: 1,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'preview':
                      onPreview();
                    case 'edit':
                      onOpen();
                    case 'guests':
                      onGuests();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'preview', child: Text('Xem thiệp')),
                  PopupMenuItem(value: 'edit', child: Text('Sửa')),
                  PopupMenuItem(value: 'guests', child: Text('Khách RSVP')),
                  PopupMenuItem(value: 'delete', child: Text('Xoá')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

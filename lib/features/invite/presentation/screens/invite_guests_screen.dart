import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:codebase_app/app/di/injection.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/widget.dart';
import 'package:codebase_app/features/invite/data/models/invite_guest_model.dart';
import 'package:codebase_app/features/invite/presentation/cubit/invite_guests_cubit.dart';

class InviteGuestsScreen extends StatelessWidget {
  final String eventId;
  final String? eventTitle;

  const InviteGuestsScreen({
    super.key,
    required this.eventId,
    this.eventTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InviteGuestsCubit(
        repository: getIt.get(),
        eventId: eventId,
      )..load(),
      child: _InviteGuestsView(eventTitle: eventTitle),
    );
  }
}

class _InviteGuestsView extends StatelessWidget {
  final String? eventTitle;
  const _InviteGuestsView({this.eventTitle});

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return BaseScreen(
      colorBg: tokens.surface,
      customAppBar: BaseAppBar(
        title: eventTitle?.isNotEmpty == true ? 'Khách · $eventTitle' : 'Khách mời',
        actions: [
          IconButton(
            onPressed: () => _showAddGuest(context),
            icon: Icon(Icons.person_add_alt_1, color: tokens.onPrimary),
          ),
        ],
      ),
      floatingButton: FloatingActionButton.extended(
        onPressed: () => _showAddGuest(context),
        backgroundColor: tokens.primary,
        foregroundColor: tokens.onPrimary,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Thêm khách'),
      ),
      body: BlocConsumer<InviteGuestsCubit, InviteGuestsState>(
        listenWhen: (p, c) => p.error != c.error,
        listener: (context, state) {
          if (state.error != null) {
            BaseSnackBar.error(context, state.error!);
          }
        },
        builder: (context, state) {
          if (state.status == InviteGuestsStatus.loading ||
              state.status == InviteGuestsStatus.initial) {
            return const LoadingTemplate();
          }
          if (state.status == InviteGuestsStatus.failure) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BaseTextLabel(
                    state.error ?? 'Không tải được danh sách khách',
                    color: tokens.error,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  BaseButton(
                    type: BaseButtonType.primary,
                    title: 'Thử lại',
                    animateOnInit: false,
                    onTap: () => context.read<InviteGuestsCubit>().load(),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<InviteGuestsCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              children: [
                _StatsRow(stats: state.stats, filter: state.filter),
                const SizedBox(height: 16),
                if (state.visible.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 48),
                    child: Column(
                      children: [
                        Icon(Icons.groups_outlined, size: 48, color: tokens.hint),
                        const SizedBox(height: 12),
                        BaseTextLabel(
                          'Chưa có khách nào',
                          color: tokens.title,
                          fontWeight: FontWeight.w600,
                        ),
                        const SizedBox(height: 6),
                        BaseTextLabel(
                          'Thêm khách để theo dõi RSVP trên thiết bị.',
                          color: tokens.hint,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else
                  for (final guest in state.visible)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _GuestCard(guest: guest),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showAddGuest(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final tokens = AppColorTokens.of(ctx);
        return AlertDialog(
          backgroundColor: tokens.surface,
          title: BaseTextLabel(
            'Thêm khách',
            fontWeight: FontWeight.w700,
            color: tokens.title,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Tên *'),
              ),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Số điện thoại'),
              ),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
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
              child: const Text('Thêm'),
            ),
          ],
        );
      },
    );
    if (ok == true && context.mounted) {
      final name = nameCtrl.text.trim();
      if (name.isEmpty) {
        BaseSnackBar.error(context, 'Nhập tên khách');
      } else {
        final success = await context.read<InviteGuestsCubit>().addGuest(
              name: name,
              phone: phoneCtrl.text.trim(),
              email: emailCtrl.text.trim(),
            );
        if (context.mounted && success) {
          BaseSnackBar.success(context, 'Đã thêm khách');
        }
      }
    }
    nameCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
  }
}

class _StatsRow extends StatelessWidget {
  final InviteRsvpStats stats;
  final String? filter;
  const _StatsRow({required this.stats, required this.filter});

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final items = <(String?, String, int)>[
      (null, 'Tất cả', stats.total),
      ('ATTENDING', 'Tham dự', stats.attending),
      ('PENDING', 'Chờ', stats.pending),
      ('DECLINED', 'Từ chối', stats.declined),
      ('MAYBE', 'Chưa chắc', stats.maybe),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                selected: filter == item.$1,
                label: BaseTextLabel(
                  '${item.$2} (${item.$3})',
                  fontSize: 12,
                  color: filter == item.$1 ? tokens.onPrimary : tokens.title,
                ),
                selectedColor: tokens.primary,
                backgroundColor: tokens.surfaceDisabled,
                onSelected: (_) =>
                    context.read<InviteGuestsCubit>().setFilter(item.$1),
              ),
            ),
        ],
      ),
    );
  }
}

class _GuestCard extends StatelessWidget {
  final InviteGuestModel guest;
  const _GuestCard({required this.guest});

  Color _statusColor(AppColorTokens tokens) {
    switch (guest.rsvpStatus.toUpperCase()) {
      case 'ATTENDING':
        return tokens.primary;
      case 'DECLINED':
        return tokens.error;
      case 'MAYBE':
        return tokens.secondary;
      default:
        return tokens.hint;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final color = _statusColor(tokens);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tokens.border.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(Icons.person_outline, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseTextLabel(
                  guest.name,
                  fontWeight: FontWeight.w700,
                  color: tokens.title,
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: BaseTextLabel(
                    guest.statusLabel,
                    fontSize: 11,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (guest.phone?.isNotEmpty == true) ...[
                  const SizedBox(height: 6),
                  BaseTextLabel(guest.phone!, fontSize: 12, color: tokens.hint),
                ],
                if (guest.rsvpNote?.isNotEmpty == true) ...[
                  const SizedBox(height: 4),
                  BaseTextLabel(
                    guest.rsvpNote!,
                    fontSize: 12,
                    color: tokens.hint,
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'copy' && guest.invitationUrl != null) {
                await Clipboard.setData(
                  ClipboardData(text: guest.invitationUrl!),
                );
                if (context.mounted) {
                  BaseSnackBar.success(context, 'Đã sao chép link mời');
                }
              } else if (value == 'delete') {
                CustomDialogUtil.showDialogConfirm(
                  context,
                  title: 'Xoá khách?',
                  content: 'Xoá “${guest.name}” khỏi danh sách?',
                  titleSubmit: 'Xoá',
                  onSubmit: () async {
                    final ok = await context
                        .read<InviteGuestsCubit>()
                        .deleteGuest(guest.id);
                    if (context.mounted && ok) {
                      BaseSnackBar.success(context, 'Đã xoá khách');
                    }
                  },
                );
              }
            },
            itemBuilder: (_) => [
              if (guest.invitationUrl?.isNotEmpty == true)
                const PopupMenuItem(
                  value: 'copy',
                  child: Text('Sao chép link mời'),
                ),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Xoá'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

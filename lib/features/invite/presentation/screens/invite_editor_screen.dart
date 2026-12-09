import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:codebase_app/app/di/injection.dart';
import 'package:codebase_app/core/network/api_constant.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/widget.dart';
import 'package:codebase_app/domain/repositories/media_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:codebase_app/app/router/app_router.dart';
import 'package:codebase_app/features/invite/domain/invite_field_schema.dart';
import 'package:codebase_app/features/invite/presentation/cubit/invite_editor_cubit.dart';
import 'package:codebase_app/features/invite/presentation/cubit/invite_editor_state.dart';
import 'package:codebase_app/features/invite/presentation/widgets/invite_web_preview.dart';

class InviteEditorScreen extends StatelessWidget {
  final String eventId;

  const InviteEditorScreen({super.key, required this.eventId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InviteEditorCubit(
        repository: getIt.get(),
        eventId: eventId,
      )..load(),
      child: const _InviteEditorView(),
    );
  }
}

class _InviteEditorView extends StatefulWidget {
  const _InviteEditorView();

  @override
  State<_InviteEditorView> createState() => _InviteEditorViewState();
}

class _InviteEditorViewState extends State<_InviteEditorView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _titleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return BlocConsumer<InviteEditorCubit, InviteEditorState>(
      listenWhen: (p, c) =>
          p.error != c.error ||
          p.title != c.title ||
          p.status != c.status,
      listener: (context, state) {
        if (state.error != null &&
            state.status != InviteEditorStatus.loading) {
          BaseSnackBar.error(context, state.error!);
        }
        if (_titleController.text != state.title &&
            state.status == InviteEditorStatus.ready) {
          _titleController.text = state.title;
        }
      },
      builder: (context, state) {
        return BaseScreen(
          colorBg: tokens.surface,
          customAppBar: BaseAppBar(
            title: 'Sửa thiệp',
            actions: [
              if (state.event?.id != null)
                IconButton(
                  tooltip: 'Khách RSVP',
                  onPressed: () => context.push(
                    AppRoutes.inviteGuestsPath(state.event!.id),
                    extra: {'title': state.title},
                  ),
                  icon: Icon(Icons.groups_outlined, color: tokens.onPrimary),
                ),
              if (!state.readOnly)
                TextButton(
                  onPressed: state.status == InviteEditorStatus.saving
                      ? null
                      : () => _save(context, publish: false),
                  child: BaseTextLabel(
                    'Lưu',
                    color: tokens.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          body: _buildBody(context, state, tokens),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    InviteEditorState state,
    AppColorTokens tokens,
  ) {
    if (state.status == InviteEditorStatus.loading ||
        state.status == InviteEditorStatus.initial) {
      return const LoadingTemplate();
    }
    if (state.status == InviteEditorStatus.failure) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BaseTextLabel(
                state.error ?? 'Không mở được editor',
                color: tokens.error,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              BaseButton(
                type: BaseButtonType.primary,
                title: 'Thử lại',
                animateOnInit: false,
                onTap: () => context.read<InviteEditorCubit>().load(),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            controller: _titleController,
            enabled: !state.readOnly,
            onChanged: context.read<InviteEditorCubit>().setTitle,
            decoration: InputDecoration(
              labelText: 'Tên sự kiện',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        TabBar(
          controller: _tabs,
          labelColor: tokens.primary,
          unselectedLabelColor: tokens.hint,
          indicatorColor: tokens.primary,
          tabs: const [
            Tab(text: 'Nội dung'),
            Tab(text: 'Giao diện'),
            Tab(text: 'Xem trước'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _ContentTab(state: state),
              _ThemeTab(state: state),
              _PreviewTab(state: state),
            ],
          ),
        ),
        if (!state.readOnly)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: BaseButton(
                      type: BaseButtonType.outline,
                      title: state.dirty ? 'Lưu nháp*' : 'Lưu nháp',
                      animateOnInit: false,
                      isLoading: state.status == InviteEditorStatus.saving,
                      onTap: () => _save(context, publish: false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: BaseButton(
                      type: BaseButtonType.primary,
                      title: state.isPublished ? 'Cập nhật' : 'Xuất bản',
                      animateOnInit: false,
                      isLoading: state.status == InviteEditorStatus.saving,
                      onTap: () => _save(context, publish: !state.isPublished),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _save(BuildContext context, {required bool publish}) async {
    final cubit = context.read<InviteEditorCubit>();
    final ok = await cubit.save(publish: publish);
    if (!context.mounted) return;
    if (ok) {
      BaseSnackBar.success(
        context,
        publish ? 'Đã xuất bản thiệp' : 'Đã lưu bản nháp',
      );
    }
  }
}

class _ContentTab extends StatelessWidget {
  final InviteEditorState state;
  const _ContentTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    if (state.fields.isEmpty) {
      return Center(
        child: BaseTextLabel(
          'Mẫu chưa có trường nội dung để sửa.',
          color: tokens.hint,
          textAlign: TextAlign.center,
        ),
      );
    }

    final grouped = <InviteFieldGroup, List<InviteFieldDef>>{};
    for (final f in state.fields) {
      grouped.putIfAbsent(f.group, () => []).add(f);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        for (final meta in inviteFieldGroups)
          if (grouped[meta.key]?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            BaseTextLabel(
              meta.title,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: tokens.title,
            ),
            const SizedBox(height: 4),
            BaseTextLabel(meta.text, fontSize: 12, color: tokens.hint),
            const SizedBox(height: 12),
            for (final field in grouped[meta.key]!)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _FieldEditor(
                  field: field,
                  value: state.values[field.key],
                  readOnly: state.readOnly,
                  onChanged: (v) =>
                      context.read<InviteEditorCubit>().setValue(field.key, v),
                ),
              ),
          ],
      ],
    );
  }
}

class _FieldEditor extends StatelessWidget {
  final InviteFieldDef field;
  final dynamic value;
  final bool readOnly;
  final ValueChanged<dynamic> onChanged;

  const _FieldEditor({
    required this.field,
    required this.value,
    required this.readOnly,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    switch (field.kind) {
      case InviteFieldKind.textarea:
        return _TextField(
          label: field.label,
          value: value?.toString() ?? '',
          maxLines: 4,
          enabled: !readOnly,
          required: field.required,
          hint: field.placeholder,
          onChanged: onChanged,
        );
      case InviteFieldKind.datetime:
        return _DateField(
          label: field.label,
          value: value?.toString(),
          enabled: !readOnly,
          onChanged: onChanged,
        );
      case InviteFieldKind.image:
        return _ImageField(
          label: field.label,
          value: value?.toString() ?? '',
          enabled: !readOnly,
          onChanged: onChanged,
        );
      case InviteFieldKind.gallery:
        return _LinesField(
          label: field.label,
          value: _asStringList(value),
          enabled: !readOnly,
          hint: 'Mỗi dòng một URL ảnh',
          onChanged: onChanged,
        );
      case InviteFieldKind.lines:
        return _LinesField(
          label: field.label,
          value: _asStringList(value),
          enabled: !readOnly,
          hint: field.hint ?? 'Mỗi dòng một câu',
          onChanged: onChanged,
        );
      case InviteFieldKind.items:
        return _ItemsField(
          field: field,
          value: value is List
              ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
              : const <Map<String, dynamic>>[],
          enabled: !readOnly,
          onChanged: onChanged,
        );
      case InviteFieldKind.url:
      case InviteFieldKind.video:
      case InviteFieldKind.text:
      case InviteFieldKind.colors:
        return _TextField(
          label: field.label,
          value: value is List
              ? (value as List).join(', ')
              : value?.toString() ?? '',
          enabled: !readOnly,
          required: field.required,
          hint: field.placeholder ?? field.hint,
          keyboardType: field.kind == InviteFieldKind.url ||
                  field.kind == InviteFieldKind.video
              ? TextInputType.url
              : TextInputType.text,
          onChanged: (v) {
            if (field.kind == InviteFieldKind.colors) {
              onChanged(
                v
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList(),
              );
            } else {
              onChanged(v);
            }
          },
        );
    }
  }

  List<String> _asStringList(dynamic value) {
    if (value is List) {
      return value.map((e) {
        if (e is String) return e;
        if (e is Map && e['url'] != null) return e['url'].toString();
        return e.toString();
      }).toList();
    }
    if (value is String && value.isNotEmpty) return [value];
    return const [];
  }
}

class _TextField extends StatelessWidget {
  final String label;
  final String value;
  final bool enabled;
  final bool required;
  final String? hint;
  final int maxLines;
  final TextInputType keyboardType;
  final ValueChanged<String> onChanged;

  const _TextField({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
    this.required = false,
    this.hint,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: value,
      enabled: enabled,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: required ? '$label *' : label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final String? value;
  final bool enabled;
  final ValueChanged<String> onChanged;

  const _DateField({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    DateTime? parsed;
    if (value != null && value!.isNotEmpty) {
      parsed = DateTime.tryParse(value!);
    }
    final display = parsed == null
        ? 'Chọn ngày giờ'
        : '${parsed.day.toString().padLeft(2, '0')}/'
            '${parsed.month.toString().padLeft(2, '0')}/'
            '${parsed.year} '
            '${parsed.hour.toString().padLeft(2, '0')}:'
            '${parsed.minute.toString().padLeft(2, '0')}';

    return InkWell(
      onTap: !enabled
          ? null
          : () async {
              final date = await showDatePicker(
                context: context,
                initialDate: parsed ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );
              if (date == null || !context.mounted) return;
              final time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(parsed ?? DateTime.now()),
              );
              final merged = DateTime(
                date.year,
                date.month,
                date.day,
                time?.hour ?? 0,
                time?.minute ?? 0,
              );
              onChanged(merged.toUtc().toIso8601String());
            },
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          suffixIcon: Icon(Icons.event, color: tokens.hint),
        ),
        child: BaseTextLabel(
          display,
          color: parsed == null ? tokens.hint : tokens.title,
        ),
      ),
    );
  }
}

class _ImageField extends StatelessWidget {
  final String label;
  final String value;
  final bool enabled;
  final ValueChanged<String> onChanged;

  const _ImageField({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  String? _resolve(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http')) return url;
    return '${ApiConstant.storageHost}$url';
  }

  Future<void> _pick(BuildContext context) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;
    try {
      final media = await getIt.get<MediaRepository>().uploadMedia(
            File(file.path),
          );
      onChanged(media.url);
      if (context.mounted) {
        BaseSnackBar.success(context, 'Đã tải ảnh lên');
      }
    } catch (e) {
      if (context.mounted) {
        BaseSnackBar.error(context, e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final url = _resolve(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TextField(
          label: label,
          value: value,
          enabled: enabled,
          hint: 'URL ảnh hoặc tải lên',
          keyboardType: TextInputType.url,
          onChanged: onChanged,
        ),
        const SizedBox(height: 8),
        if (url != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: BaseNetworkImage(url: url, fit: BoxFit.cover),
            ),
          ),
        if (enabled) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: BaseButton(
              type: BaseButtonType.outline,
              title: 'Tải ảnh lên',
              borderRadius: 10,
              height: 40,
              animateOnInit: false,
              onTap: () => _pick(context),
            ),
          ),
        ] else if (url == null)
          BaseTextLabel('Chưa có ảnh', color: tokens.hint, fontSize: 12),
      ],
    );
  }
}

class _LinesField extends StatelessWidget {
  final String label;
  final List<String> value;
  final bool enabled;
  final String? hint;
  final ValueChanged<List<String>> onChanged;

  const _LinesField({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return _TextField(
      label: label,
      value: value.join('\n'),
      enabled: enabled,
      maxLines: 5,
      hint: hint,
      onChanged: (text) {
        onChanged(
          text
              .split('\n')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList(),
        );
      },
    );
  }
}

class _ItemsField extends StatelessWidget {
  final InviteFieldDef field;
  final List<Map<String, dynamic>> value;
  final bool enabled;
  final ValueChanged<List<Map<String, dynamic>>> onChanged;

  const _ItemsField({
    required this.field,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final itemFields = field.itemFields ??
        const [
          InviteItemField(key: 'title', label: 'Tiêu đề'),
          InviteItemField(key: 'description', label: 'Mô tả'),
        ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BaseTextLabel(
          field.label,
          fontWeight: FontWeight.w600,
          color: tokens.title,
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < value.length; i++) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tokens.border.withValues(alpha: 0.45)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    BaseTextLabel(
                      '#${i + 1}',
                      fontWeight: FontWeight.w700,
                      color: tokens.primary,
                    ),
                    const Spacer(),
                    if (enabled)
                      IconButton(
                        onPressed: () {
                          final next = [...value]..removeAt(i);
                          onChanged(next);
                        },
                        icon: Icon(Icons.delete_outline, color: tokens.error),
                      ),
                  ],
                ),
                for (final sub in itemFields)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _TextField(
                      label: sub.label,
                      value: value[i][sub.key]?.toString() ?? '',
                      enabled: enabled,
                      onChanged: (text) {
                        final next = [
                          for (var j = 0; j < value.length; j++)
                            Map<String, dynamic>.from(value[j]),
                        ];
                        next[i][sub.key] = text;
                        onChanged(next);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (enabled)
          BaseButton(
            type: BaseButtonType.outline,
            title: 'Thêm mục',
            borderRadius: 10,
            animateOnInit: false,
            onTap: () {
              final blank = <String, dynamic>{
                for (final f in itemFields) f.key: '',
              };
              onChanged([...value, blank]);
            },
          ),
      ],
    );
  }
}

class _ThemeTab extends StatelessWidget {
  final InviteEditorState state;
  const _ThemeTab({required this.state});

  static const _presets = <(String, String)>[
    ('#B76E79', 'Rose'),
    ('#C4A484', 'Sand'),
    ('#5B7C6E', 'Sage'),
    ('#3D5A80', 'Ocean'),
    ('#8B5E3C', 'Cocoa'),
  ];

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final accent = state.theme['--el-accent']?.toString() ??
        state.theme['accent']?.toString() ??
        '';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        BaseTextLabel(
          'Màu nhấn',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: tokens.title,
        ),
        const SizedBox(height: 8),
        BaseTextLabel(
          'Chọn preset — áp dụng vào theme của thiệp khi xem trên web.',
          fontSize: 12,
          color: tokens.hint,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final preset in _presets)
              ChoiceChip(
                label: Text(preset.$2),
                selected: accent.toUpperCase() == preset.$1.toUpperCase(),
                onSelected: state.readOnly
                    ? null
                    : (_) {
                        context.read<InviteEditorCubit>().setThemeToken(
                              '--el-accent',
                              preset.$1,
                            );
                      },
                selectedColor: tokens.primary.withValues(alpha: 0.15),
                avatar: CircleAvatar(
                  backgroundColor: Color(
                    int.parse(preset.$1.replaceFirst('#', '0xFF')),
                  ),
                  radius: 8,
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _TextField(
          label: 'Màu accent (hex)',
          value: accent,
          enabled: !state.readOnly,
          hint: '#B76E79',
          onChanged: (v) => context
              .read<InviteEditorCubit>()
              .setThemeToken('--el-accent', v.trim()),
        ),
      ],
    );
  }
}

class _PreviewTab extends StatelessWidget {
  final InviteEditorState state;
  const _PreviewTab({required this.state});

  Map<String, dynamic> _livePayload() {
    final data = Map<String, dynamic>.from(state.values);
    if (state.theme.isNotEmpty) {
      data['theme'] = state.theme;
    }
    return {
      'templateId': state.templateSlug.isNotEmpty
          ? state.templateSlug
          : 'wedding-basic',
      'title': state.title,
      'slug': state.event?.slug ?? 'preview',
      'data': data,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final publishedUrl = state.inviteUrl ??
        (state.event?.slug != null &&
                state.event!.slug!.isNotEmpty &&
                state.isPublished
            ? ApiConstant.inviteUrl(state.event!.slug!)
            : null);

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: InviteWebPreview.shouldShowPhoneFrame(context)
                ? const EdgeInsets.fromLTRB(16, 8, 16, 8)
                : EdgeInsets.zero,
            child: InviteWebPreview.live(
              livePayload: _livePayload(),
              editable: !state.readOnly,
              onFieldChange: (key, value) {
                context
                    .read<InviteEditorCubit>()
                    .setValueFromPreview(key, value);
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BaseTextLabel(
                state.readOnly
                    ? 'Chỉ xem.'
                    : 'Two-way: sửa form bên Nội dung hoặc chạm chữ có viền đứt trên thiệp.',
                fontSize: 12,
                color: tokens.hint,
                textAlign: TextAlign.center,
              ),
              if (publishedUrl != null) ...[
                const SizedBox(height: 8),
                BaseButton(
                  type: BaseButtonType.outline,
                  title: 'Sao chép link thiệp',
                  animateOnInit: false,
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: publishedUrl));
                    if (context.mounted) {
                      BaseSnackBar.success(context, 'Đã sao chép link');
                    }
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:codebase_app/core/network/api_constant.dart';
import 'package:codebase_app/features/invite/data/repositories/invite_repository.dart';
import 'package:codebase_app/features/invite/domain/invite_field_schema.dart';
import 'package:codebase_app/features/invite/presentation/cubit/invite_editor_state.dart';

class InviteEditorCubit extends Cubit<InviteEditorState> {
  final InviteRepository _repository;
  final String eventId;

  InviteEditorCubit({
    required InviteRepository repository,
    required this.eventId,
  })  : _repository = repository,
        super(const InviteEditorState());

  Future<void> load() async {
    emit(state.copyWith(status: InviteEditorStatus.loading, clearError: true));
    try {
      final event = await _repository.getEvent(eventId);
      String templateSlug = event.template?.slug ?? '';
      Map<String, dynamic> schema = {};
      Map<String, dynamic> theme = {};
      String? inviteUrl;
      var readOnly = false;

      try {
        final customization = await _repository.getCustomization(eventId);
        templateSlug =
            customization['templateSlug']?.toString() ?? templateSlug;
        inviteUrl = customization['reactInviteUrl']?.toString();
        readOnly = customization['readOnly'] == true;
        final templateData = customization['templateData'];
        if (templateData is Map) {
          schema = Map<String, dynamic>.from(templateData);
        }
      } catch (_) {
        // customization may require permissions; fall back to public demo
      }

      if (templateSlug.isNotEmpty) {
        try {
          final demo = await _repository.getTemplateDemo(templateSlug);
          final data = demo['data'];
          if (data is Map && schema.isEmpty) {
            schema = Map<String, dynamic>.from(data);
          } else if (data is Map) {
            // merge missing keys from demo sample
            final demoMap = Map<String, dynamic>.from(data);
            for (final e in demoMap.entries) {
              schema.putIfAbsent(e.key, () => e.value);
            }
          }
          if (templateSlug.isEmpty) {
            templateSlug = demo['templateId']?.toString() ?? templateSlug;
          }
        } catch (_) {}
      }

      theme = flattenInviteTheme(schema['theme']);
      final eventTheme = event.eventData?['theme'];
      if (eventTheme != null) {
        theme = {...theme, ...flattenInviteTheme(eventTheme)};
      }

      final samples = sampleInviteValues(schema);
      final values = <String, dynamic>{
        ...samples,
        ...?event.eventData,
      }..remove('theme');

      final fields = buildInviteFields({
        ...schema,
        for (final e in values.entries)
          if (!schema.containsKey(e.key)) e.key: e.value,
      });

      if (inviteUrl == null &&
          event.slug != null &&
          event.slug!.isNotEmpty &&
          event.isPublished) {
        inviteUrl = ApiConstant.inviteUrl(event.slug!);
      }

      emit(
        state.copyWith(
          status: InviteEditorStatus.ready,
          event: event,
          templateSlug: templateSlug,
          title: event.title,
          fields: fields,
          values: values,
          theme: theme,
          inviteUrl: inviteUrl,
          readOnly: readOnly,
          dirty: false,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: InviteEditorStatus.failure,
          error: e.toString(),
        ),
      );
    }
  }

  void setTitle(String title) {
    emit(state.copyWith(title: title, dirty: true));
  }

  void setValue(String key, dynamic value) {
    if (state.values[key]?.toString() == value?.toString()) return;
    final next = Map<String, dynamic>.from(state.values)..[key] = value;
    emit(state.copyWith(values: next, dirty: true));
  }

  /// Apply a change that originated from Host contentEditable (two-way).
  void setValueFromPreview(String key, String value) => setValue(key, value);

  void setThemeToken(String key, String value) {
    final next = Map<String, dynamic>.from(state.theme)..[key] = value;
    emit(state.copyWith(theme: next, dirty: true));
  }

  String? validateRequired() {
    final missing = state.fields
        .where((f) => f.required && _isEmpty(state.values[f.key]))
        .map((f) => f.label)
        .toList();
    if (missing.isEmpty) return null;
    return 'Còn thiếu: ${missing.join(', ')}';
  }

  Future<bool> save({bool publish = false}) async {
    if (state.readOnly) return false;
    if (publish) {
      final missing = validateRequired();
      if (missing != null) {
        emit(state.copyWith(error: missing));
        return false;
      }
    }

    emit(state.copyWith(status: InviteEditorStatus.saving, clearError: true));
    try {
      final visible = state.fields.map((f) => f.key).toSet();
      final kept = <String, dynamic>{};
      for (final e in state.values.entries) {
        if (visible.contains(e.key) || !_isEmpty(e.value)) {
          kept[e.key] = e.value;
        }
      }
      if (state.theme.isNotEmpty) {
        kept['theme'] = state.theme;
      }

      final title = state.title.trim().isNotEmpty
          ? state.title.trim()
          : _autoTitle();

      var event = await _repository.updateEvent(
        eventId,
        title: title,
        venue: state.values['venue']?.toString(),
        eventDate: state.values['eventDate']?.toString(),
        coverImageUrl: state.values['coverImage']?.toString() ??
            state.values['backgroundImage']?.toString(),
        eventData: kept,
      );

      String? inviteUrl = state.inviteUrl;
      if (publish && !event.isPublished) {
        event = await _repository.publishEvent(eventId);
        if (event.slug != null && event.slug!.isNotEmpty) {
          inviteUrl = ApiConstant.inviteUrl(event.slug!);
        }
      }

      emit(
        state.copyWith(
          status: InviteEditorStatus.ready,
          event: event,
          title: event.title,
          dirty: false,
          inviteUrl: inviteUrl,
          clearError: true,
        ),
      );
      return true;
    } catch (e) {
      emit(
        state.copyWith(
          status: InviteEditorStatus.ready,
          error: e.toString(),
        ),
      );
      return false;
    }
  }

  String _autoTitle() {
    final groom = state.values['groomName']?.toString().trim() ?? '';
    final bride = state.values['brideName']?.toString().trim() ?? '';
    if (groom.isNotEmpty && bride.isNotEmpty) {
      return 'Lễ cưới $groom & $bride';
    }
    return state.event?.title ?? 'Thiệp của tôi';
  }

  bool _isEmpty(dynamic v) {
    if (v == null) return true;
    if (v is String) return v.trim().isEmpty;
    if (v is List) return v.isEmpty;
    if (v is Map) return v.isEmpty;
    return false;
  }
}

import 'package:equatable/equatable.dart';
import 'package:codebase_app/features/invite/data/models/invite_event_model.dart';
import 'package:codebase_app/features/invite/domain/invite_field_schema.dart';

enum InviteEditorStatus { initial, loading, ready, saving, failure }

class InviteEditorState extends Equatable {
  final InviteEditorStatus status;
  final String? error;
  final InviteEventModel? event;
  final String templateSlug;
  final String title;
  final List<InviteFieldDef> fields;
  final Map<String, dynamic> values;
  final Map<String, dynamic> theme;
  final bool dirty;
  final String? inviteUrl;
  final bool readOnly;

  const InviteEditorState({
    this.status = InviteEditorStatus.initial,
    this.error,
    this.event,
    this.templateSlug = '',
    this.title = '',
    this.fields = const [],
    this.values = const {},
    this.theme = const {},
    this.dirty = false,
    this.inviteUrl,
    this.readOnly = false,
  });

  bool get isPublished => event?.isPublished ?? false;

  InviteEditorState copyWith({
    InviteEditorStatus? status,
    String? error,
    bool clearError = false,
    InviteEventModel? event,
    String? templateSlug,
    String? title,
    List<InviteFieldDef>? fields,
    Map<String, dynamic>? values,
    Map<String, dynamic>? theme,
    bool? dirty,
    String? inviteUrl,
    bool clearInviteUrl = false,
    bool? readOnly,
  }) {
    return InviteEditorState(
      status: status ?? this.status,
      error: clearError ? null : (error ?? this.error),
      event: event ?? this.event,
      templateSlug: templateSlug ?? this.templateSlug,
      title: title ?? this.title,
      fields: fields ?? this.fields,
      values: values ?? this.values,
      theme: theme ?? this.theme,
      dirty: dirty ?? this.dirty,
      inviteUrl: clearInviteUrl ? null : (inviteUrl ?? this.inviteUrl),
      readOnly: readOnly ?? this.readOnly,
    );
  }

  @override
  List<Object?> get props => [
        status,
        error,
        event,
        templateSlug,
        title,
        fields,
        values,
        theme,
        dirty,
        inviteUrl,
        readOnly,
      ];
}

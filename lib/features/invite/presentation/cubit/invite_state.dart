import 'package:equatable/equatable.dart';
import 'package:codebase_app/features/invite/data/models/invite_event_model.dart';
import 'package:codebase_app/features/invite/data/models/invite_template_model.dart';

enum InviteLoadStatus { initial, loading, success, failure }

class InviteState extends Equatable {
  final InviteLoadStatus eventsStatus;
  final List<InviteEventModel> events;
  final String? eventsError;

  final InviteLoadStatus catalogStatus;
  final List<InviteTemplateModel> templates;
  final String? catalogError;
  final String? catalogType;
  final String? catalogSearch;

  final bool creating;
  final String? createError;
  final InviteEventModel? createdEvent;

  const InviteState({
    this.eventsStatus = InviteLoadStatus.initial,
    this.events = const [],
    this.eventsError,
    this.catalogStatus = InviteLoadStatus.initial,
    this.templates = const [],
    this.catalogError,
    this.catalogType,
    this.catalogSearch,
    this.creating = false,
    this.createError,
    this.createdEvent,
  });

  InviteState copyWith({
    InviteLoadStatus? eventsStatus,
    List<InviteEventModel>? events,
    String? eventsError,
    bool clearEventsError = false,
    InviteLoadStatus? catalogStatus,
    List<InviteTemplateModel>? templates,
    String? catalogError,
    bool clearCatalogError = false,
    String? catalogType,
    String? catalogSearch,
    bool? creating,
    String? createError,
    bool clearCreateError = false,
    InviteEventModel? createdEvent,
    bool clearCreatedEvent = false,
  }) {
    return InviteState(
      eventsStatus: eventsStatus ?? this.eventsStatus,
      events: events ?? this.events,
      eventsError: clearEventsError ? null : (eventsError ?? this.eventsError),
      catalogStatus: catalogStatus ?? this.catalogStatus,
      templates: templates ?? this.templates,
      catalogError:
          clearCatalogError ? null : (catalogError ?? this.catalogError),
      catalogType: catalogType ?? this.catalogType,
      catalogSearch: catalogSearch ?? this.catalogSearch,
      creating: creating ?? this.creating,
      createError:
          clearCreateError ? null : (createError ?? this.createError),
      createdEvent:
          clearCreatedEvent ? null : (createdEvent ?? this.createdEvent),
    );
  }

  @override
  List<Object?> get props => [
        eventsStatus,
        events,
        eventsError,
        catalogStatus,
        templates,
        catalogError,
        catalogType,
        catalogSearch,
        creating,
        createError,
        createdEvent,
      ];
}

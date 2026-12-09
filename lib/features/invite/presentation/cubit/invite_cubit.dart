import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:codebase_app/features/invite/data/models/invite_event_model.dart';
import 'package:codebase_app/features/invite/data/models/invite_template_model.dart';
import 'package:codebase_app/features/invite/data/repositories/invite_repository.dart';
import 'package:codebase_app/features/invite/presentation/cubit/invite_state.dart';

class InviteCubit extends Cubit<InviteState> {
  final InviteRepository _repository;

  InviteCubit({required InviteRepository repository})
      : _repository = repository,
        super(const InviteState());

  Future<void> loadMyEvents({bool refresh = false}) async {
    if (refresh || state.eventsStatus == InviteLoadStatus.initial) {
      emit(
        state.copyWith(
          eventsStatus: InviteLoadStatus.loading,
          clearEventsError: true,
        ),
      );
    }
    try {
      final events = await _repository.getMyEvents(page: 1, size: 100);
      emit(
        state.copyWith(
          events: events,
          eventsStatus: InviteLoadStatus.success,
          clearEventsError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          eventsStatus: InviteLoadStatus.failure,
          eventsError: e.toString(),
        ),
      );
    }
  }

  Future<void> loadCatalog({String? type, String? search}) async {
    emit(
      state.copyWith(
        catalogStatus: InviteLoadStatus.loading,
        catalogType: type,
        catalogSearch: search,
        clearCatalogError: true,
      ),
    );
    try {
      final templates = await _repository.getCatalog(
        page: 1,
        size: 100,
        type: type,
        search: search,
      );
      emit(
        state.copyWith(
          templates: templates,
          catalogStatus: InviteLoadStatus.success,
          clearCatalogError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          catalogStatus: InviteLoadStatus.failure,
          catalogError: e.toString(),
        ),
      );
    }
  }

  Future<InviteEventModel?> createFromTemplate(
    InviteTemplateModel template, {
    String? title,
  }) async {
    emit(
      state.copyWith(
        creating: true,
        clearCreateError: true,
        clearCreatedEvent: true,
      ),
    );
    try {
      final event = await _repository.createEventFromTemplate(
        template: template,
        title: title,
      );
      final nextEvents = [event, ...state.events];
      emit(
        state.copyWith(
          creating: false,
          createdEvent: event,
          events: nextEvents,
          eventsStatus: InviteLoadStatus.success,
          clearCreateError: true,
        ),
      );
      return event;
    } catch (e) {
      emit(
        state.copyWith(
          creating: false,
          createError: e.toString(),
        ),
      );
      return null;
    }
  }

  Future<bool> deleteEvent(String id) async {
    try {
      await _repository.deleteEvent(id);
      emit(
        state.copyWith(
          events: state.events.where((e) => e.id != id).toList(),
        ),
      );
      return true;
    } catch (e) {
      emit(state.copyWith(eventsError: e.toString()));
      return false;
    }
  }

  void clearCreatedEvent() {
    emit(state.copyWith(clearCreatedEvent: true));
  }
}

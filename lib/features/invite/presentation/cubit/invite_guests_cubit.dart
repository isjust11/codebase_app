import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:codebase_app/features/invite/data/models/invite_guest_model.dart';
import 'package:codebase_app/features/invite/data/repositories/invite_repository.dart';

enum InviteGuestsStatus { initial, loading, ready, failure }

class InviteGuestsState extends Equatable {
  final InviteGuestsStatus status;
  final List<InviteGuestModel> guests;
  final InviteRsvpStats stats;
  final String? filter;
  final String? error;
  final bool saving;

  const InviteGuestsState({
    this.status = InviteGuestsStatus.initial,
    this.guests = const [],
    this.stats = const InviteRsvpStats(),
    this.filter,
    this.error,
    this.saving = false,
  });

  List<InviteGuestModel> get visible {
    final f = filter;
    if (f == null || f.isEmpty) return guests;
    return guests.where((g) => g.rsvpStatus.toUpperCase() == f).toList();
  }

  InviteGuestsState copyWith({
    InviteGuestsStatus? status,
    List<InviteGuestModel>? guests,
    InviteRsvpStats? stats,
    String? filter,
    bool clearFilter = false,
    String? error,
    bool clearError = false,
    bool? saving,
  }) {
    return InviteGuestsState(
      status: status ?? this.status,
      guests: guests ?? this.guests,
      stats: stats ?? this.stats,
      filter: clearFilter ? null : (filter ?? this.filter),
      error: clearError ? null : (error ?? this.error),
      saving: saving ?? this.saving,
    );
  }

  @override
  List<Object?> get props => [status, guests, stats, filter, error, saving];
}

class InviteGuestsCubit extends Cubit<InviteGuestsState> {
  final InviteRepository _repository;
  final String eventId;

  InviteGuestsCubit({
    required InviteRepository repository,
    required this.eventId,
  })  : _repository = repository,
        super(const InviteGuestsState());

  Future<void> load() async {
    emit(state.copyWith(status: InviteGuestsStatus.loading, clearError: true));
    try {
      final results = await Future.wait([
        _repository.getGuests(eventId),
        _repository.getRsvpStats(eventId),
      ]);
      emit(
        state.copyWith(
          status: InviteGuestsStatus.ready,
          guests: results[0] as List<InviteGuestModel>,
          stats: results[1] as InviteRsvpStats,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: InviteGuestsStatus.failure,
          error: e.toString(),
        ),
      );
    }
  }

  void setFilter(String? status) {
    emit(state.copyWith(filter: status, clearFilter: status == null));
  }

  Future<bool> addGuest({
    required String name,
    String? phone,
    String? email,
    String? group,
  }) async {
    emit(state.copyWith(saving: true, clearError: true));
    try {
      final guest = await _repository.createGuest(
        eventId,
        name: name,
        phone: phone,
        email: email,
        group: group,
      );
      emit(
        state.copyWith(
          saving: false,
          guests: [guest, ...state.guests],
        ),
      );
      await _refreshStats();
      return true;
    } catch (e) {
      emit(state.copyWith(saving: false, error: e.toString()));
      return false;
    }
  }

  Future<bool> deleteGuest(String guestId) async {
    try {
      await _repository.deleteGuest(eventId, guestId);
      emit(
        state.copyWith(
          guests: state.guests.where((g) => g.id != guestId).toList(),
        ),
      );
      await _refreshStats();
      return true;
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
      return false;
    }
  }

  Future<void> _refreshStats() async {
    try {
      final stats = await _repository.getRsvpStats(eventId);
      emit(state.copyWith(stats: stats));
    } catch (_) {}
  }
}

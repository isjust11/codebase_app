import 'package:codebase_app/core/network/network.dart';
import 'package:codebase_app/features/invite/data/models/invite_event_model.dart';
import 'package:codebase_app/features/invite/data/models/invite_guest_model.dart';
import 'package:codebase_app/features/invite/data/models/invite_template_model.dart';

class InviteRemoteDataSource {
  final Network _network;

  InviteRemoteDataSource({required Network network}) : _network = network;

  Future<List<InviteTemplateModel>> getCatalog({
    int page = 1,
    int size = 50,
    String? search,
    String? type,
  }) async {
    try {
      final response = await _network.get(
        url: ApiConstant.templatesCatalog,
        params: {
          'page': page,
          'size': size,
          if (search != null && search.isNotEmpty) 'search': search,
          if (type != null && type.isNotEmpty) 'type': type,
        },
      );
      if (!response.isSuccess) {
        throw response.message;
      }
      final rows = _extractList(response.data);
      return rows
          .whereType<Map>()
          .map((e) => InviteTemplateModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      throw e.toString();
    }
  }

  Future<List<InviteEventModel>> getMyEvents({
    int page = 1,
    int size = 50,
    String? search,
  }) async {
    try {
      final response = await _network.get(
        url: ApiConstant.events,
        params: {
          'page': page,
          'size': size,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );
      if (!response.isSuccess) {
        throw response.message;
      }
      final rows = _extractList(response.data);
      return rows
          .whereType<Map>()
          .map((e) => InviteEventModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      throw e.toString();
    }
  }

  Future<InviteEventModel> createEvent({
    required String title,
    required String templateId,
    String? type,
    Map<String, dynamic>? eventData,
  }) async {
    try {
      final response = await _network.post(
        url: ApiConstant.events,
        body: {
          'title': title,
          'templateId': templateId,
          if (type != null && type.isNotEmpty) 'type': type,
          if (eventData != null) 'eventData': eventData,
        },
      );
      if (!response.isSuccess) {
        throw response.message;
      }
      final raw = response.data;
      if (raw is! Map) {
        throw 'Invalid create event response';
      }
      return InviteEventModel.fromJson(Map<String, dynamic>.from(raw));
    } catch (e) {
      throw e.toString();
    }
  }

  Future<InviteEventModel> getEvent(String id) async {
    try {
      final response = await _network.get(url: ApiConstant.eventById(id));
      if (!response.isSuccess) {
        throw response.message;
      }
      final raw = response.data;
      if (raw is! Map) {
        throw 'Invalid event response';
      }
      return InviteEventModel.fromJson(Map<String, dynamic>.from(raw));
    } catch (e) {
      throw e.toString();
    }
  }

  Future<void> deleteEvent(String id) async {
    try {
      final response = await _network.delete(url: ApiConstant.eventById(id));
      if (!response.isSuccess) {
        throw response.message;
      }
    } catch (e) {
      throw e.toString();
    }
  }

  Future<InviteEventModel> updateEvent(
    String id, {
    String? title,
    String? venue,
    String? eventDate,
    String? coverImageUrl,
    Map<String, dynamic>? eventData,
    String? status,
  }) async {
    try {
      final response = await _network.put(
        url: ApiConstant.eventById(id),
        body: {
          if (title != null) 'title': title,
          if (venue != null) 'venue': venue,
          if (eventDate != null) 'eventDate': eventDate,
          if (coverImageUrl != null) 'coverImageUrl': coverImageUrl,
          if (eventData != null) 'eventData': eventData,
          if (status != null) 'status': status,
        },
      );
      if (!response.isSuccess) {
        throw response.message;
      }
      final raw = response.data;
      if (raw is! Map) throw 'Invalid update event response';
      return InviteEventModel.fromJson(Map<String, dynamic>.from(raw));
    } catch (e) {
      throw e.toString();
    }
  }

  Future<InviteEventModel> publishEvent(String id) async {
    try {
      final response = await _network.post(url: ApiConstant.eventPublish(id));
      if (!response.isSuccess) {
        throw response.message;
      }
      final raw = response.data;
      if (raw is! Map) throw 'Invalid publish response';
      return InviteEventModel.fromJson(Map<String, dynamic>.from(raw));
    } catch (e) {
      throw e.toString();
    }
  }

  /// Public demo payload: `{ templateId, title, data }`.
  Future<Map<String, dynamic>> getTemplateDemo(String slug) async {
    try {
      final response = await _network.get(
        url: ApiConstant.templateDemo(slug),
      );
      if (!response.isSuccess && response.status != 200) {
        throw response.message.isNotEmpty
            ? response.message
            : 'Không tải được schema mẫu';
      }
      final raw = response.data;
      if (raw is! Map) throw 'Invalid template demo response';
      return Map<String, dynamic>.from(raw);
    } catch (e) {
      throw e.toString();
    }
  }

  Future<Map<String, dynamic>> getCustomization(String id) async {
    try {
      final response = await _network.get(
        url: ApiConstant.eventCustomization(id),
      );
      if (!response.isSuccess) {
        throw response.message;
      }
      final raw = response.data;
      if (raw is! Map) throw 'Invalid customization response';
      return Map<String, dynamic>.from(raw);
    } catch (e) {
      throw e.toString();
    }
  }

  Future<List<InviteGuestModel>> getGuests(
    String eventId, {
    int page = 1,
    int size = 100,
    String? search,
  }) async {
    try {
      final response = await _network.get(
        url: ApiConstant.eventGuests(eventId),
        params: {
          'page': page,
          'size': size,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );
      if (!response.isSuccess) throw response.message;
      return _extractList(response.data)
          .whereType<Map>()
          .map((e) => InviteGuestModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      throw e.toString();
    }
  }

  Future<InviteRsvpStats> getRsvpStats(String eventId) async {
    try {
      final response = await _network.get(
        url: ApiConstant.eventRsvpStats(eventId),
      );
      if (!response.isSuccess) throw response.message;
      final raw = response.data;
      if (raw is! Map) throw 'Invalid RSVP stats';
      return InviteRsvpStats.fromJson(Map<String, dynamic>.from(raw));
    } catch (e) {
      throw e.toString();
    }
  }

  Future<InviteGuestModel> createGuest(
    String eventId, {
    required String name,
    String? phone,
    String? email,
    String? group,
  }) async {
    try {
      final response = await _network.post(
        url: ApiConstant.eventGuests(eventId),
        body: {
          'name': name,
          if (phone != null && phone.isNotEmpty) 'phone': phone,
          if (email != null && email.isNotEmpty) 'email': email,
          if (group != null && group.isNotEmpty) 'group': group,
          'source': 'MANUAL',
        },
      );
      if (!response.isSuccess) throw response.message;
      final raw = response.data;
      if (raw is! Map) throw 'Invalid create guest response';
      return InviteGuestModel.fromJson(Map<String, dynamic>.from(raw));
    } catch (e) {
      throw e.toString();
    }
  }

  Future<void> deleteGuest(String eventId, String guestId) async {
    try {
      final response = await _network.delete(
        url: ApiConstant.eventGuestById(eventId, guestId),
      );
      if (!response.isSuccess) throw response.message;
    } catch (e) {
      throw e.toString();
    }
  }

  List<dynamic> _extractList(dynamic payload) {
    if (payload == null) return const [];
    if (payload is List) return payload;
    if (payload is Map) {
      final data = payload['data'];
      if (data is List) return data;
    }
    return const [];
  }
}

import 'package:codebase_app/features/invite/data/datasources/invite_remote_data_source.dart';
import 'package:codebase_app/features/invite/data/models/invite_event_model.dart';
import 'package:codebase_app/features/invite/data/models/invite_guest_model.dart';
import 'package:codebase_app/features/invite/data/models/invite_template_model.dart';

class InviteRepository {
  final InviteRemoteDataSource _dataSource;

  InviteRepository({required InviteRemoteDataSource dataSource})
      : _dataSource = dataSource;

  Future<List<InviteTemplateModel>> getCatalog({
    int page = 1,
    int size = 50,
    String? search,
    String? type,
  }) {
    return _dataSource.getCatalog(
      page: page,
      size: size,
      search: search,
      type: type,
    );
  }

  Future<List<InviteEventModel>> getMyEvents({
    int page = 1,
    int size = 50,
    String? search,
  }) {
    return _dataSource.getMyEvents(page: page, size: size, search: search);
  }

  Future<InviteEventModel> createEventFromTemplate({
    required InviteTemplateModel template,
    String? title,
    Map<String, dynamic>? eventData,
  }) {
    return _dataSource.createEvent(
      title: (title != null && title.trim().isNotEmpty)
          ? title.trim()
          : template.name,
      templateId: template.id,
      type: template.type,
      eventData: eventData ?? const {},
    );
  }

  Future<InviteEventModel> getEvent(String id) => _dataSource.getEvent(id);

  Future<void> deleteEvent(String id) => _dataSource.deleteEvent(id);

  Future<InviteEventModel> updateEvent(
    String id, {
    String? title,
    String? venue,
    String? eventDate,
    String? coverImageUrl,
    Map<String, dynamic>? eventData,
    String? status,
  }) {
    return _dataSource.updateEvent(
      id,
      title: title,
      venue: venue,
      eventDate: eventDate,
      coverImageUrl: coverImageUrl,
      eventData: eventData,
      status: status,
    );
  }

  Future<InviteEventModel> publishEvent(String id) =>
      _dataSource.publishEvent(id);

  Future<Map<String, dynamic>> getTemplateDemo(String slug) =>
      _dataSource.getTemplateDemo(slug);

  Future<Map<String, dynamic>> getCustomization(String id) =>
      _dataSource.getCustomization(id);

  Future<List<InviteGuestModel>> getGuests(
    String eventId, {
    int page = 1,
    int size = 100,
    String? search,
  }) {
    return _dataSource.getGuests(
      eventId,
      page: page,
      size: size,
      search: search,
    );
  }

  Future<InviteRsvpStats> getRsvpStats(String eventId) =>
      _dataSource.getRsvpStats(eventId);

  Future<InviteGuestModel> createGuest(
    String eventId, {
    required String name,
    String? phone,
    String? email,
    String? group,
  }) {
    return _dataSource.createGuest(
      eventId,
      name: name,
      phone: phone,
      email: email,
      group: group,
    );
  }

  Future<void> deleteGuest(String eventId, String guestId) =>
      _dataSource.deleteGuest(eventId, guestId);
}

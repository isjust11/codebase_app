class InviteEventTemplateRef {
  final String? id;
  final String? slug;
  final String? name;
  final String? thumbnailUrl;

  const InviteEventTemplateRef({
    this.id,
    this.slug,
    this.name,
    this.thumbnailUrl,
  });

  factory InviteEventTemplateRef.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const InviteEventTemplateRef();
    return InviteEventTemplateRef(
      id: json['id']?.toString(),
      slug: json['slug']?.toString(),
      name: json['name']?.toString(),
      thumbnailUrl: json['thumbnailUrl']?.toString(),
    );
  }
}

class InviteEventModel {
  final String id;
  final String title;
  final String? slug;
  final String? type;
  final String status;
  final String? eventDate;
  final String? venue;
  final String? coverImageUrl;
  final String? templateId;
  final InviteEventTemplateRef? template;
  final Map<String, dynamic>? eventData;
  final String? createdAt;
  final String? updatedAt;

  const InviteEventModel({
    required this.id,
    required this.title,
    this.slug,
    this.type,
    required this.status,
    this.eventDate,
    this.venue,
    this.coverImageUrl,
    this.templateId,
    this.template,
    this.eventData,
    this.createdAt,
    this.updatedAt,
  });

  factory InviteEventModel.fromJson(Map<String, dynamic> json) {
    return InviteEventModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      slug: json['slug']?.toString(),
      type: json['type']?.toString(),
      status: json['status']?.toString() ?? 'DRAFT',
      eventDate: json['eventDate']?.toString(),
      venue: json['venue']?.toString(),
      coverImageUrl: json['coverImageUrl']?.toString(),
      templateId: json['templateId']?.toString(),
      template: InviteEventTemplateRef.fromJson(
        json['template'] is Map<String, dynamic>
            ? json['template'] as Map<String, dynamic>
            : null,
      ),
      eventData: json['eventData'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['eventData'] as Map)
          : null,
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
    );
  }

  bool get isPublished => status.toUpperCase() == 'PUBLISHED';

  String get statusLabel {
    switch (status.toUpperCase()) {
      case 'PUBLISHED':
        return 'Đã xuất bản';
      case 'ARCHIVED':
        return 'Đã lưu trữ';
      default:
        return 'Bản nháp';
    }
  }

  String? get thumbnail {
    if (coverImageUrl != null && coverImageUrl!.isNotEmpty) {
      return coverImageUrl;
    }
    return template?.thumbnailUrl;
  }
}

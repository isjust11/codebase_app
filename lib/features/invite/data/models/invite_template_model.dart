class InviteTemplateModel {
  final String id;
  final String name;
  final String slug;
  final String type;
  final String? description;
  final String? thumbnailUrl;
  final bool isPremium;

  const InviteTemplateModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.type,
    this.description,
    this.thumbnailUrl,
    this.isPremium = false,
  });

  factory InviteTemplateModel.fromJson(Map<String, dynamic> json) {
    return InviteTemplateModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      type: json['type']?.toString() ?? 'EVENT',
      description: json['description']?.toString(),
      thumbnailUrl: json['thumbnailUrl']?.toString(),
      isPremium: json['isPremium'] == true,
    );
  }

  String get typeLabel {
    switch (type.toUpperCase()) {
      case 'WEDDING':
        return 'Cưới';
      case 'BIRTHDAY':
        return 'Sinh nhật';
      case 'EVENT':
        return 'Sự kiện';
      default:
        return 'Khác';
    }
  }
}

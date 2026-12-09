class InviteRsvpStats {
  final int pending;
  final int attending;
  final int declined;
  final int maybe;
  final int total;

  const InviteRsvpStats({
    this.pending = 0,
    this.attending = 0,
    this.declined = 0,
    this.maybe = 0,
    this.total = 0,
  });

  factory InviteRsvpStats.fromJson(Map<String, dynamic> json) {
    int read(String key) => int.tryParse('${json[key] ?? 0}') ?? 0;
    return InviteRsvpStats(
      pending: read('PENDING'),
      attending: read('ATTENDING'),
      declined: read('DECLINED'),
      maybe: read('MAYBE'),
      total: read('total'),
    );
  }
}

class InviteGuestModel {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final String? group;
  final String rsvpStatus;
  final String? rsvpNote;
  final int plusOnes;
  final String? invitationUrl;
  final String? viewedAt;
  final String? respondedAt;

  const InviteGuestModel({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.group,
    required this.rsvpStatus,
    this.rsvpNote,
    this.plusOnes = 0,
    this.invitationUrl,
    this.viewedAt,
    this.respondedAt,
  });

  factory InviteGuestModel.fromJson(Map<String, dynamic> json) {
    return InviteGuestModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      group: json['group']?.toString(),
      rsvpStatus: json['rsvpStatus']?.toString() ?? 'PENDING',
      rsvpNote: json['rsvpNote']?.toString(),
      plusOnes: int.tryParse('${json['plusOnes'] ?? 0}') ?? 0,
      invitationUrl: json['invitationUrl']?.toString(),
      viewedAt: json['viewedAt']?.toString(),
      respondedAt: json['respondedAt']?.toString(),
    );
  }

  String get statusLabel {
    switch (rsvpStatus.toUpperCase()) {
      case 'ATTENDING':
        return 'Tham dự';
      case 'DECLINED':
        return 'Từ chối';
      case 'MAYBE':
        return 'Chưa chắc';
      default:
        return 'Chờ phản hồi';
    }
  }
}

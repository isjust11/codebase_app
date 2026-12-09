import 'dart:convert';

enum InviteFieldKind {
  text,
  textarea,
  datetime,
  image,
  gallery,
  lines,
  url,
  video,
  items,
  colors,
}

enum InviteFieldGroup { couple, time, message, media, gift, other }

class InviteItemField {
  final String key;
  final String label;
  final InviteFieldKind kind;

  const InviteItemField({
    required this.key,
    required this.label,
    this.kind = InviteFieldKind.text,
  });
}

class InviteFieldDef {
  final String key;
  final String label;
  final InviteFieldKind kind;
  final InviteFieldGroup group;
  final String? placeholder;
  final String? hint;
  final bool required;
  final List<InviteItemField>? itemFields;

  const InviteFieldDef({
    required this.key,
    required this.label,
    required this.kind,
    required this.group,
    this.placeholder,
    this.hint,
    this.required = false,
    this.itemFields,
  });
}

class InviteFieldGroupMeta {
  final InviteFieldGroup key;
  final String title;
  final String text;

  const InviteFieldGroupMeta({
    required this.key,
    required this.title,
    required this.text,
  });
}

const inviteFieldGroups = <InviteFieldGroupMeta>[
  InviteFieldGroupMeta(
    key: InviteFieldGroup.couple,
    title: 'Cô dâu & chú rể',
    text: 'Tên, ảnh và vài lời giới thiệu.',
  ),
  InviteFieldGroupMeta(
    key: InviteFieldGroup.time,
    title: 'Thời gian & địa điểm',
    text: 'Lịch và địa điểm tổ chức.',
  ),
  InviteFieldGroupMeta(
    key: InviteFieldGroup.message,
    title: 'Lời mời',
    text: 'Nội dung khách đọc khi mở thiệp.',
  ),
  InviteFieldGroupMeta(
    key: InviteFieldGroup.media,
    title: 'Ảnh & video',
    text: 'Ảnh bìa, album và video.',
  ),
  InviteFieldGroupMeta(
    key: InviteFieldGroup.gift,
    title: 'Mừng cưới',
    text: 'Tài khoản nhận quà — có thể để trống.',
  ),
  InviteFieldGroupMeta(
    key: InviteFieldGroup.other,
    title: 'Thông tin khác',
    text: 'Các mục riêng của mẫu.',
  ),
];

const _hidden = {'theme', 'locale', 'slug', 'templateId', 'footerCredit'};

const _known = <String, Map<String, Object?>>{
  'groomName': {'label': 'Tên chú rể', 'group': InviteFieldGroup.couple},
  'brideName': {'label': 'Tên cô dâu', 'group': InviteFieldGroup.couple},
  'groomPhoto': {
    'label': 'Ảnh chú rể',
    'group': InviteFieldGroup.couple,
    'kind': InviteFieldKind.image,
  },
  'bridePhoto': {
    'label': 'Ảnh cô dâu',
    'group': InviteFieldGroup.couple,
    'kind': InviteFieldKind.image,
  },
  'groomParents': {'label': 'Bố mẹ nhà trai', 'group': InviteFieldGroup.couple},
  'brideParents': {'label': 'Bố mẹ nhà gái', 'group': InviteFieldGroup.couple},
  'coupleIntro': {
    'label': 'Đôi lời về hai bạn',
    'group': InviteFieldGroup.couple,
    'kind': InviteFieldKind.textarea,
  },
  'eventDate': {
    'label': 'Ngày giờ tổ chức',
    'group': InviteFieldGroup.time,
    'kind': InviteFieldKind.datetime,
  },
  'eventDateDisplay': {
    'label': 'Cách ghi ngày trên thiệp',
    'group': InviteFieldGroup.time,
  },
  'city': {'label': 'Thành phố', 'group': InviteFieldGroup.time},
  'hosts': {'label': 'Gia đình đứng ra mời', 'group': InviteFieldGroup.couple},
  'venue': {'label': 'Nơi tổ chức', 'group': InviteFieldGroup.time},
  'address': {'label': 'Địa chỉ', 'group': InviteFieldGroup.time},
  'mapsUrl': {
    'label': 'Link Google Maps',
    'group': InviteFieldGroup.time,
    'kind': InviteFieldKind.url,
  },
  'greeting': {'label': 'Lời chào', 'group': InviteFieldGroup.message},
  'welcomeLines': {
    'label': 'Lời mời',
    'group': InviteFieldGroup.message,
    'kind': InviteFieldKind.lines,
  },
  'invitation': {
    'label': 'Lời mời',
    'group': InviteFieldGroup.message,
    'kind': InviteFieldKind.textarea,
  },
  'footerMessage': {
    'label': 'Lời cảm ơn cuối thiệp',
    'group': InviteFieldGroup.message,
    'kind': InviteFieldKind.textarea,
  },
  'coverImage': {
    'label': 'Ảnh bìa',
    'group': InviteFieldGroup.media,
    'kind': InviteFieldKind.image,
  },
  'backgroundImage': {
    'label': 'Ảnh nền',
    'group': InviteFieldGroup.media,
    'kind': InviteFieldKind.image,
  },
  'album': {
    'label': 'Album ảnh',
    'group': InviteFieldGroup.media,
    'kind': InviteFieldKind.gallery,
  },
  'gallery': {
    'label': 'Album ảnh',
    'group': InviteFieldGroup.media,
    'kind': InviteFieldKind.gallery,
  },
  'videoUrl': {
    'label': 'Video (YouTube)',
    'group': InviteFieldGroup.media,
    'kind': InviteFieldKind.video,
  },
  'gifts': {
    'label': 'Tài khoản mừng cưới',
    'group': InviteFieldGroup.gift,
    'kind': InviteFieldKind.items,
  },
  'schedule': {
    'label': 'Lịch trình',
    'group': InviteFieldGroup.time,
    'kind': InviteFieldKind.items,
  },
  'events': {
    'label': 'Lịch trình ngày cưới',
    'group': InviteFieldGroup.time,
    'kind': InviteFieldKind.items,
  },
  'story': {
    'label': 'Chuyện tình',
    'group': InviteFieldGroup.message,
    'kind': InviteFieldKind.items,
  },
};

final _imageKey = RegExp(r'(photo|image|img|avatar|cover|banner|thumbnail|logo|qr)', caseSensitive: false);
final _galleryKey = RegExp(r'(album|gallery|photos|images)', caseSensitive: false);
final _longKey = RegExp(r'(intro|message|story|description|note|content|letter|quote)', caseSensitive: false);
final _imageUrl = RegExp(r'\.(png|jpe?g|webp|gif|avif)(\?|$)', caseSensitive: false);

dynamic unwrapInviteValue(dynamic raw) {
  if (raw is! Map) return _decodeIfJsonString(raw);
  if (!raw.containsKey('value') && !raw.containsKey('type')) return raw;
  final type = raw['type']?.toString().toUpperCase() ?? '';
  final val = raw['value'];
  if (val is String &&
      (type == 'ARRAY' ||
          type == 'TEXT_ARRAY' ||
          type == 'RAW' ||
          type == 'THEME' ||
          val.trim().startsWith('{') ||
          val.trim().startsWith('['))) {
    return _decodeIfJsonString(val);
  }
  return val;
}

String _humanize(String key) {
  final words = key
      .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}')
      .replaceAll(RegExp(r'[_-]+'), ' ')
      .trim();
  if (words.isEmpty) return key;
  return words[0].toUpperCase() + words.substring(1).toLowerCase();
}

bool _isIsoDate(dynamic v) =>
    v is String && RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}').hasMatch(v);

InviteFieldKind? _kindFromType(String? type) {
  switch ((type ?? '').toUpperCase()) {
    case 'IMAGE':
      return InviteFieldKind.image;
    case 'DATE':
      return InviteFieldKind.datetime;
    case 'URL':
      return InviteFieldKind.url;
    case 'TEXT_ARRAY':
      return InviteFieldKind.lines;
    case 'ARRAY':
      return InviteFieldKind.items;
    case 'TEXTAREA':
      return InviteFieldKind.textarea;
    default:
      return null;
  }
}

InviteFieldKind _inferKind(String key, dynamic value) {
  if (value is List) {
    if (value.isNotEmpty && value.first is Map) return InviteFieldKind.items;
    if (_galleryKey.hasMatch(key) ||
        value.any((v) => v is String && _imageUrl.hasMatch(v))) {
      return InviteFieldKind.gallery;
    }
    return InviteFieldKind.lines;
  }
  if (RegExp(r'date|time', caseSensitive: false).hasMatch(key) &&
      _isIsoDate(value)) {
    return InviteFieldKind.datetime;
  }
  if (_imageKey.hasMatch(key) || (value is String && _imageUrl.hasMatch(value))) {
    return InviteFieldKind.image;
  }
  if (RegExp(r'video|youtube', caseSensitive: false).hasMatch(key)) {
    return InviteFieldKind.video;
  }
  if (RegExp(r'url|link|maps', caseSensitive: false).hasMatch(key)) {
    return InviteFieldKind.url;
  }
  if (_longKey.hasMatch(key) || (value is String && value.length > 90)) {
    return InviteFieldKind.textarea;
  }
  return InviteFieldKind.text;
}

InviteFieldGroup _groupOf(String key, InviteFieldKind kind) {
  if (RegExp(r'groom|bride|couple|parent', caseSensitive: false).hasMatch(key)) {
    return InviteFieldGroup.couple;
  }
  if (RegExp(r'date|time|venue|address|map|location|rsvp', caseSensitive: false)
      .hasMatch(key)) {
    return InviteFieldGroup.time;
  }
  if (RegExp(r'gift|bank|account', caseSensitive: false).hasMatch(key)) {
    return InviteFieldGroup.gift;
  }
  if (kind == InviteFieldKind.image ||
      kind == InviteFieldKind.gallery ||
      kind == InviteFieldKind.video) {
    return InviteFieldGroup.media;
  }
  if (kind == InviteFieldKind.textarea || kind == InviteFieldKind.lines) {
    return InviteFieldGroup.message;
  }
  return InviteFieldGroup.other;
}

List<InviteItemField> _itemFieldsOf(dynamic sample) {
  if (sample is! Map) {
    return const [
      InviteItemField(key: 'title', label: 'Tiêu đề'),
      InviteItemField(key: 'time', label: 'Giờ'),
      InviteItemField(key: 'description', label: 'Mô tả'),
    ];
  }
  return sample.keys.map((k) {
    final key = k.toString();
    final kind = _imageKey.hasMatch(key)
        ? InviteFieldKind.image
        : RegExp(r'url|link|maps', caseSensitive: false).hasMatch(key)
            ? InviteFieldKind.url
            : InviteFieldKind.text;
    return InviteItemField(key: key, label: _humanize(key), kind: kind);
  }).toList();
}

/// Builds editable fields from demo/template schema map.
List<InviteFieldDef> buildInviteFields(Map<String, dynamic> schema) {
  final fields = <InviteFieldDef>[];
  for (final entry in schema.entries) {
    final key = entry.key;
    if (_hidden.contains(key) || key.startsWith('_')) continue;
    final raw = entry.value;
    if (raw is Map) {
      final type = raw['type']?.toString().toUpperCase() ?? '';
      if (type == 'THEME' || type == 'RAW') continue;
    }
    final meta = raw is Map ? raw : const <String, dynamic>{};
    final value = unwrapInviteValue(raw);
    // Fix JSON-encoded arrays/objects from string values
    final decoded = _decodeIfJsonString(value);
    final known = _known[key];
    final kind = (known?['kind'] as InviteFieldKind?) ??
        _kindFromType(meta['type']?.toString()) ??
        _inferKind(key, decoded);
    final finalKind =
        kind == InviteFieldKind.items &&
                decoded is List &&
                decoded.isNotEmpty &&
                decoded.every((v) => v is String)
            ? InviteFieldKind.lines
            : kind;
    final itemSample = decoded is List &&
            decoded.isNotEmpty &&
            decoded.first is Map
        ? decoded.first
        : null;
    fields.add(
      InviteFieldDef(
        key: key,
        label: meta['labelVi']?.toString() ??
            known?['label']?.toString() ??
            _humanize(key),
        kind: finalKind,
        group: (known?['group'] as InviteFieldGroup?) ??
            _groupOf(key, finalKind),
        placeholder: meta['placeHolder']?.toString(),
        required: meta['required'] == true,
        itemFields: finalKind == InviteFieldKind.items
            ? _itemFieldsOf(itemSample)
            : null,
      ),
    );
  }
  return fields;
}

dynamic _decodeIfJsonString(dynamic value) {
  if (value is! String) return value;
  final t = value.trim();
  if (!(t.startsWith('{') || t.startsWith('['))) return value;
  try {
    return jsonDecode(t);
  } catch (_) {
    return value;
  }
}

Map<String, dynamic> sampleInviteValues(Map<String, dynamic> schema) {
  final out = <String, dynamic>{};
  for (final e in schema.entries) {
    if (e.key == 'theme') continue;
    out[e.key] = unwrapInviteValue(e.value);
  }
  return out;
}

Map<String, dynamic> flattenInviteTheme(dynamic raw) {
  if (raw is String) {
    return {};
  }
  if (raw is! Map) return {};
  final obj = Map<String, dynamic>.from(raw);
  if (obj['tokens'] is Map) {
    return {
      ...flattenInviteTheme(obj['tokens']),
      ...Map<String, dynamic>.from(obj)..remove('tokens'),
    };
  }
  if ((obj['type'] == 'THEME' || obj['type'] == 'RAW') &&
      obj.containsKey('value')) {
    return flattenInviteTheme(obj['value']);
  }
  obj.remove('type');
  obj.remove('id');
  return obj;
}

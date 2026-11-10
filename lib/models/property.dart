import 'dart:convert';

/// A property listing served by the Naren Housing WordPress REST API.
class Property {
  Property({
    required this.id,
    required this.slug,
    required this.title,
    required this.link,
    required this.contentHtml,
    required this.type,
    required this.location,
    required this.status,
    required this.labels,
    this.images = const [],
  });

  final int id;
  final String slug;
  final String title;
  final String link;
  final String contentHtml;
  final String type;
  final String location;
  final String status;
  final List<String> labels;
  final List<String> images;

  /// Plain text of the listing body, whitespace collapsed.
  String get description {
    final text = contentHtml
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</(p|li|h[1-6])>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&#8217;', '\u2019')
        .replaceAll('&#8211;', '\u2013')
        .replaceAll('&quot;', '"');
    return text
        .split('\n')
        .map((l) => l.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((l) => l.isNotEmpty)
        .join('\n');
  }

  /// Lines from the body that look like "Label: Value" specs.
  Map<String, String> get specs {
    final out = <String, String>{};
    for (final line in description.split('\n')) {
      final i = line.indexOf(':');
      if (i <= 0 || i > 32) continue;
      final key = line.substring(0, i).trim();
      final value = line.substring(i + 1).trim();
      if (key.isEmpty || value.isEmpty || value.length > 60) continue;
      if (key.split(' ').length > 4) continue;
      out[key] = value;
    }
    return out;
  }

  /// First sentence or two, for listing cards.
  String get summary {
    final d = description.replaceAll('\n', ' ');
    if (d.length <= 130) return d;
    return '${d.substring(0, 130).trimRight()}…';
  }

  Property withImages(List<String> urls) => Property(
        id: id,
        slug: slug,
        title: title,
        link: link,
        contentHtml: contentHtml,
        type: type,
        location: location,
        status: status,
        labels: labels,
        images: urls,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'title': title,
        'link': link,
        'contentHtml': contentHtml,
        'type': type,
        'location': location,
        'status': status,
        'labels': labels,
        'images': images,
      };

  factory Property.fromJson(Map<String, dynamic> json) => Property(
        id: (json['id'] as num?)?.toInt() ?? 0,
        slug: json['slug'] as String? ?? '',
        title: json['title'] as String? ?? '',
        link: json['link'] as String? ?? '',
        contentHtml: json['contentHtml'] as String? ?? '',
        type: json['type'] as String? ?? '',
        location: json['location'] as String? ?? '',
        status: json['status'] as String? ?? '',
        labels: (json['labels'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        images: (json['images'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );

  /// Parses one entry of `/wp/v2/property?_embed=1`.
  factory Property.fromWp(Map<String, dynamic> json) {
    String rendered(dynamic v) {
      if (v is Map && v['rendered'] is String) return _decode(v['rendered'] as String);
      return '';
    }

    String termName(String taxonomy) {
      final embedded = json['_embedded'];
      if (embedded is Map && embedded['wp:term'] is List) {
        for (final group in embedded['wp:term'] as List) {
          if (group is! List) continue;
          for (final t in group) {
            if (t is Map && t['taxonomy'] == taxonomy) {
              return _decode((t['name'] ?? '').toString());
            }
          }
        }
      }
      return '';
    }

    final labels = <String>[];
    final embedded = json['_embedded'];
    if (embedded is Map && embedded['wp:term'] is List) {
      for (final group in embedded['wp:term'] as List) {
        if (group is! List) continue;
        for (final t in group) {
          if (t is Map && t['taxonomy'] == 'property_label') {
            labels.add(_decode((t['name'] ?? '').toString()));
          }
        }
      }
    }

    return Property(
      id: (json['id'] as num?)?.toInt() ?? 0,
      slug: json['slug'] as String? ?? '',
      title: rendered(json['title']),
      link: json['link'] as String? ?? '',
      contentHtml: rendered(json['content']),
      type: termName('property_type'),
      location: termName('property_location'),
      status: termName('property_status'),
      labels: labels,
    );
  }

  static String _decode(String s) {
    try {
      return utf8.decode(latin1.encode(s), allowMalformed: true);
    } catch (_) {
      return s;
    }
  }
}

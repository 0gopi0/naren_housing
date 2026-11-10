import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/property.dart';

/// Thin client for narenhousing.com's public WordPress REST API.
class WpApi {
  WpApi({http.Client? client}) : _client = client ?? http.Client();

  static const base = 'https://narenhousing.com';
  static const apiRoot = '$base/wp-json';
  static const _timeout = Duration(seconds: 25);

  final http.Client _client;

  Future<List<Property>> fetchProperties() async {
    final uri = Uri.parse('$apiRoot/wp/v2/property?per_page=100&orderby=date&order=desc&_embed=1');
    final res = await _client.get(uri, headers: _headers).timeout(_timeout);
    if (res.statusCode != 200) {
      throw WpApiException('Server returned ${res.statusCode}');
    }
    final decoded = jsonDecode(utf8.decode(res.bodyBytes));
    if (decoded is! List) throw WpApiException('Unexpected response');
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Property.fromWp)
        .where((p) => p.title.isNotEmpty)
        .toList();
  }

  /// Gallery images for a listing: media attached to the post first, then the
  /// images embedded in the published page. Best effort — failures return [].
  Future<List<String>> fetchImages(String pageUrl, {int postId = 0}) async {
    if (postId > 0) {
      final attached = await _attachedMedia(postId);
      if (attached.isNotEmpty) return attached;
    }
    if (pageUrl.isEmpty) return const [];
    try {
      final res = await _client.get(Uri.parse(pageUrl), headers: _headers).timeout(_timeout);
      if (res.statusCode != 200) return const [];
      final html = utf8.decode(res.bodyBytes, allowMalformed: true);
      const marker = 'https://narenhousing.com/wp-content/uploads/';
      // Stop characters for a URL found in HTML: space " ' ) < > \ and line breaks.
      const stops = <int>{32, 34, 39, 41, 60, 62, 92, 10, 13};
      final seen = <String>{};
      final images = <String>[];
      var cursor = 0;
      while (images.length < 8) {
        final start = html.indexOf(marker, cursor);
        if (start < 0) break;
        var end = start;
        while (end < html.length && !stops.contains(html.codeUnitAt(end))) {
          end++;
        }
        final url = html.substring(start, end);
        cursor = end < html.length ? end + 1 : end;
        final lower = url.toLowerCase();
        if (!lower.endsWith('.jpg') &&
            !lower.endsWith('.jpeg') &&
            !lower.endsWith('.png') &&
            !lower.endsWith('.webp')) {
          continue;
        }
        final name = lower.split('/').last;
        if (name.contains('logo') || name.contains('emblem') || name.contains('cropped-')) continue;
        if (name.contains('favicon') || name.contains('icon-') || name.contains('avatar')) continue;
        final stem = _stem(name);
        if (!seen.add(stem)) continue;
        images.add(url);
      }
      return images;
    } catch (_) {
      return const [];
    }
  }

  /// Images uploaded against this post, newest first, preferring a large size.
  Future<List<String>> _attachedMedia(int postId) async {
    try {
      final uri = Uri.parse(
        '$apiRoot/wp/v2/media?parent=$postId&per_page=20&media_type=image'
        '&_fields=id,source_url,media_details',
      );
      final res = await _client.get(uri, headers: _headers).timeout(_timeout);
      if (res.statusCode != 200) return const [];
      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! List) return const [];
      final urls = <String>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final details = item['media_details'];
        String? chosen;
        if (details is Map && details['sizes'] is Map) {
          final sizes = details['sizes'] as Map;
          for (final key in ['large', 'medium_large', 'full', 'medium']) {
            final size = sizes[key];
            if (size is Map && size['source_url'] is String) {
              chosen = size['source_url'] as String;
              break;
            }
          }
        }
        chosen ??= item['source_url'] as String?;
        if (chosen == null || chosen.isEmpty) continue;
        if (!urls.contains(chosen)) urls.add(chosen);
        if (urls.length >= 10) break;
      }
      return urls;
    } catch (_) {
      return const [];
    }
  }

  /// `photo-570x370.jpg` -> `photo` so only one size of each image is kept.
  static String _stem(String fileName) {
    final base = fileName.split('.').first;
    final dash = base.lastIndexOf('-');
    if (dash > 0 && base.substring(dash + 1).contains('x')) {
      return base.substring(0, dash);
    }
    return base;
  }

  /// Plain text of a WordPress page (about, privacy, ...).
  Future<String> fetchPageText(String slug) async {
    try {
      final res = await _client
          .get(Uri.parse('$apiRoot/wp/v2/pages?slug=$slug'), headers: _headers)
          .timeout(_timeout);
      if (res.statusCode != 200) return '';
      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! List || decoded.isEmpty) return '';
      final html = (decoded.first['content']?['rendered'] ?? '') as String;
      return _htmlToText(html);
    } catch (_) {
      return '';
    }
  }

  static Map<String, String> get _headers => const {
        'Accept': 'application/json',
        'User-Agent': 'NarenHousing/1.0 (Android)',
      };

  static String _htmlToText(String html) {
    final text = html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</(p|div|li|h[1-6])>', caseSensitive: false), '\n')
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
}

class WpApiException implements Exception {
  WpApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

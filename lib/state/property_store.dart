import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/wp_api.dart';
import '../models/property.dart';

/// Single source of truth for listings, saved properties and offline cache.
class PropertyStore extends ChangeNotifier {
  PropertyStore({WpApi? api}) : _api = api ?? WpApi();

  static final PropertyStore instance = PropertyStore();

  static const _cacheKey = 'properties_v1';
  static const _cacheStampKey = 'properties_v1_at';
  static const _savedKey = 'saved_ids_v1';

  final WpApi _api;

  List<Property> _properties = const [];
  final Set<int> _saved = <int>{};
  bool _loading = false;
  bool _offline = false;
  String? _error;
  DateTime? _updatedAt;

  List<Property> get properties => _properties;
  bool get loading => _loading;
  bool get offline => _offline;
  String? get error => _error;
  DateTime? get updatedAt => _updatedAt;
  Set<int> get savedIds => _saved;

  bool isSaved(int id) => _saved.contains(id);

  int get forSaleCount =>
      _properties.where((p) => p.status.toLowerCase().contains('sale')).length;

  List<String> get types {
    final set = <String>{};
    for (final p in _properties) {
      if (p.type.isNotEmpty) set.add(p.type);
    }
    final list = set.toList()..sort();
    return list;
  }

  List<String> get locations {
    final set = <String>{};
    for (final p in _properties) {
      if (p.location.isNotEmpty) set.add(p.location);
    }
    final list = set.toList()..sort();
    return list;
  }

  List<Property> get savedProperties =>
      _properties.where((p) => _saved.contains(p.id)).toList();

  Future<void> init() async {
    await _loadSaved();
    await _loadCache();
    await refresh();
  }

  Future<void> refresh() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final fresh = await _api.fetchProperties();
      _properties = fresh;
      _offline = false;
      _updatedAt = DateTime.now();
      await _saveCache(fresh);
    } catch (e) {
      _offline = true;
      if (_properties.isEmpty) {
        _error = 'Could not reach Naren Housing. Check your connection and try again.';
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<List<String>> imagesFor(Property property) async {
    if (property.images.isNotEmpty) return property.images;
    final urls = await _api.fetchImages(property.link, postId: property.id);
    if (urls.isEmpty) return const [];
    final index = _properties.indexWhere((p) => p.id == property.id);
    if (index >= 0) {
      final updated = List<Property>.of(_properties);
      updated[index] = property.withImages(urls);
      _properties = updated;
      notifyListeners();
    }
    return urls;
  }

  Future<void> toggleSaved(int id) async {
    if (!_saved.remove(id)) _saved.add(id);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_savedKey, _saved.map((e) => e.toString()).toList());
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_savedKey) ?? const [];
    _saved
      ..clear()
      ..addAll(raw.map(int.tryParse).whereType<int>());
    notifyListeners();
  }

  Future<void> _saveCache(List<Property> props) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, jsonEncode(props.map((p) => p.toJson()).toList()));
    await prefs.setInt(_cacheStampKey, DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> _loadCache() async {
    if (_properties.isNotEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    final stamp = prefs.getInt(_cacheStampKey);
    if (stamp != null) _updatedAt = DateTime.fromMillisecondsSinceEpoch(stamp);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _properties = decoded
            .whereType<Map<String, dynamic>>()
            .map(Property.fromJson)
            .toList();
        notifyListeners();
      }
    } catch (_) {
      // Corrupt cache is not fatal; the network refresh will replace it.
    }
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/anime.dart';

/// Local-only favorites list, persisted via shared_preferences as JSON.
/// Mirrors the web app's `useFavorites` hook (localStorage key 'otaku:favs').
class FavoritesProvider extends ChangeNotifier {
  static const _key = 'otaku:favs';
  final List<Anime> _items = [];

  List<Anime> get items => List.unmodifiable(_items);
  int get count => _items.length;

  bool isFavorite(int malId) => _items.any((a) => a.malId == malId);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List;
      _items
        ..clear()
        ..addAll(list.map((e) => Anime.fromJson(e as Map<String, dynamic>)));
      notifyListeners();
    } catch (_) {
      // Corrupt storage — ignore and start fresh.
    }
  }

  Future<void> toggle(Anime anime) async {
    final idx = _items.indexWhere((a) => a.malId == anime.malId);
    if (idx >= 0) {
      _items.removeAt(idx);
    } else {
      _items.insert(0, anime);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
        jsonEncode(_items.map((a) => a.toStorageJson()).toList());
    await prefs.setString(_key, encoded);
  }
}

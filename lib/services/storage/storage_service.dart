import 'dart:convert';

import 'package:rick_and_morty/models/character_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _charactersKey = 'cached_characters';
  static const String _favoritesKey = 'favorite_characters';

  static Future<void> saveCharacters(List<Character> characters) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await getCharacters();
    final combined = [...existing, ...characters];
    final unique = {for (var c in combined) c.id: c}.values.toList();
    final json = unique.map((c) => c.toJson()).toList();
    await prefs.setString(_charactersKey, jsonEncode(json));
  }

  static Future<List<Character>> getCharacters() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_charactersKey);
    if (data == null) return [];
    final List decoded = jsonDecode(data);
    return decoded.map((json) => Character.fromJson(json)).toList();
  }

  static Future<void> addFavorite(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    if (!favorites.contains(id)) {
      favorites.add(id);
      await prefs.setStringList(_favoritesKey, favorites.map((e) => e.toString()).toList());
    }
  }

  static Future<void> removeFavorite(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    favorites.remove(id);
    await prefs.setStringList(_favoritesKey, favorites.map((e) => e.toString()).toList());
  }

  static Future<List<int>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_favoritesKey) ?? [];
    return data.map((e) => int.parse(e)).toList();
  }
}

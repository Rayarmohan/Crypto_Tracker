import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesRepository {
  static const _key = 'favorite_coins';

  Future<Set<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data == null) return {};
    final list = jsonDecode(data) as List;
    return list.map((e) => e.toString()).toSet();
  }

  Future<void> addFavorite(String coinId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    favorites.add(coinId);
    await prefs.setString(_key, jsonEncode(favorites.toList()));
  }

  Future<void> removeFavorite(String coinId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    favorites.remove(coinId);
    await prefs.setString(_key, jsonEncode(favorites.toList()));
  }
}

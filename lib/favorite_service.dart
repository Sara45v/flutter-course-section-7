import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:myanime_1/anime.dart';

import 'auth_service.dart';

class FavoriteService {

  static Future<String> _getKey() async {

    final email = await AuthService.getCurrentUser();

    if (email == null) {

      throw Exception('No user is logged in');

    }

    return 'favorites_$email';

  }

  static Future<List<Anime>> getFavorites() async {

    final prefs = await SharedPreferences.getInstance();

    final key = await _getKey();

    final savedData = prefs.getString(key);

    if (savedData == null) return [];

    final List<dynamic> decodedData = jsonDecode(savedData);

    return decodedData.map((item) {

      return Anime.fromJson({

        'id': item['id'],

        'attributes': {

          'canonicalTitle': item['name'],

          'description': item['desc'],

          'posterImage': {

            'medium': item['image'],

          },

          'averageRating': item['rating'],

          'episodeCount': item['episodeCount'],

        },

      });

    }).toList();

  }

  static Future<void> addFavorite(Anime anime) async {

    final prefs = await SharedPreferences.getInstance();

    final key = await _getKey();

    final favorites = await getFavorites();

    if (favorites.any((item) => item.id == anime.id)) return;

    favorites.add(anime);

    final data = favorites.map((item) => {

      'id': item.id,

      'name': item.name,

      'desc': item.desc,

      'image': item.image,

      'rating': item.rating,

      'episodeCount': item.episodeCount,

    }).toList();

    await prefs.setString(key, jsonEncode(data));

  }

  static Future<void> removeFavorite(String animeId) async {

    final prefs = await SharedPreferences.getInstance();

    final key = await _getKey();

    final favorites = await getFavorites();

    favorites.removeWhere((item) => item.id == animeId);

    final data = favorites.map((item) => {

      'id': item.id,

      'name': item.name,

      'desc': item.desc,

      'image': item.image,

      'rating': item.rating,

      'episodeCount': item.episodeCount,

    }).toList();

    await prefs.setString(key, jsonEncode(data));

  }

}
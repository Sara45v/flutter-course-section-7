import 'package:dio/dio.dart';

import 'package:myanime_1/anime.dart';

import 'package:myanime_1/api_exception.dart';

class AnimeService {

  static final Dio _dio = Dio(

    BaseOptions(

      baseUrl: "https://kitsu.io/api/edge",

      connectTimeout: const Duration(seconds: 10),

      receiveTimeout: const Duration(seconds: 15),

      sendTimeout: const Duration(seconds: 10),

      headers: {

        "Accept": "application/vnd.api+json",

        "Content-Type": "application/vnd.api+json",

      },

    ),

  );

  static Future<List<Anime>> getAllData({int offset = 0}) async {

    try {

      final response = await _dio.get(

        "/anime",

        queryParameters: {

          "page[limit]": 20,

          "page[offset]": offset,

        },

      );

      final responseData = response.data;

      if (responseData is! Map || responseData["data"] is! List) {

        throw const ApiException(

          "Invalid data received from the server.",

        );

      }

      final List data = responseData["data"];

      final List<Anime> animes = [];

      for (final item in data) {

        try {

          if (item is Map) {

            final anime = Anime.fromJson(

              Map<String, dynamic>.from(item),

            );

            animes.add(anime);

          }

        } catch (_) {

          // Skip this anime if its data is invalid.

          continue;

        }

      }

      return animes;

    } on DioException catch (e) {

      throw ApiException.fromDioException(e);

    } on ApiException {

      rethrow;

    } catch (e) {

      throw const ApiException(

        "Failed to read data from the server.",

      );

    }

  }

}
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:movie/core/constants/api_constants.dart';
import 'package:movie/core/models/genre_model.dart';
import 'package:movie/core/network/api_result.dart';
import 'package:movie/feature/home/data/model/releases_movie_model.dart';

// Using ReleasesMovieModel as the generic Movie list model for now
// Ideally should be renamed to MovieListModel or similar, but reuse is fine.

class MovieApiService {
  static Future<ApiResult<ReleasesMovieModel>> discoverMovies({
    int page = 1,
    String? sortBy,
    String? withGenres,
    int? primaryReleaseYear,
  }) async {
    try {
      Map<String, dynamic> queryParams = {
        'api_key': ApiConstants.apiKey,
        'page': page.toString(),
      };
      if (sortBy != null) queryParams['sort_by'] = sortBy;
      if (withGenres != null) queryParams['with_genres'] = withGenres;
      if (primaryReleaseYear != null) queryParams['primary_release_year'] = primaryReleaseYear.toString();

      Uri url = Uri.https(ApiConstants.baseUrl, ApiConstants.discoverMovie, queryParams);
      var response = await http.get(url);
      var json = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiSuccess(ReleasesMovieModel.fromJson(json));
      } else {
        return ApiError("Error: ${response.statusCode}");
      }
    } catch (e) {
      return ApiError(e.toString());
    }
  }

  static Future<ApiResult<GenreResponse>> getMovieGenres() async {
    try {
      Uri url = Uri.https(ApiConstants.baseUrl, ApiConstants.genreMovieList, {
        'api_key': ApiConstants.apiKey,
      });
      var response = await http.get(url);
      var json = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiSuccess(GenreResponse.fromJson(json));
      } else {
        return ApiError("Error: ${response.statusCode}");
      }
    } catch (e) {
      return ApiError(e.toString());
    }
  }
}

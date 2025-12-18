import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:movie/core/constants/api_constants.dart';
import 'package:movie/core/models/genre_model.dart';
import 'package:movie/core/network/api_result.dart';
import 'package:movie/feature/series/data/model/series_detail_model.dart';
import 'package:movie/feature/series/data/model/series_model.dart';

class SeriesApiService {
  static Future<ApiResult<SeriesModel>> getPopularSeries({int page = 1}) async {
    return _fetchSeries(ApiConstants.tvPopularEndPoint, page: page);
  }

  static Future<ApiResult<SeriesModel>> getTopRatedSeries({
    int page = 1,
  }) async {
    return _fetchSeries(ApiConstants.tvTopRatedEndPoint, page: page);
  }

  static Future<ApiResult<SeriesModel>> getOnTheAirSeries({
    int page = 1,
  }) async {
    return _fetchSeries(ApiConstants.tvOnTheAirEndPoint, page: page);
  }

  static Future<ApiResult<SeriesModel>> discoverSeries({
    int page = 1,
    String? sortBy,
    String? withGenres,
    int? firstAirDateYear,
  }) async {
    try {
      Map<String, dynamic> queryParams = {
        'api_key': ApiConstants.apiKey,
        'page': page.toString(),
      };
      if (sortBy != null) queryParams['sort_by'] = sortBy;
      if (withGenres != null) queryParams['with_genres'] = withGenres;
      if (firstAirDateYear != null)
        queryParams['first_air_date_year'] = firstAirDateYear.toString();

      Uri url = Uri.https(
        ApiConstants.baseUrl,
        ApiConstants.discoverTv,
        queryParams,
      );
      var response = await http.get(url);
      var json = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiSuccess(SeriesModel.fromJson(json));
      } else {
        return ApiError("Error: ${response.statusCode}");
      }
    } catch (e) {
      return ApiError(e.toString());
    }
  }

  static Future<ApiResult<SeriesDetailModel>> getSeriesDetails(int id) async {
    try {
      Uri url = Uri.https(
        ApiConstants.baseUrl,
        "${ApiConstants.tvDetails}/$id",
        {'api_key': ApiConstants.apiKey},
      );
      var response = await http.get(url);
      var json = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiSuccess(SeriesDetailModel.fromJson(json));
      } else {
        return ApiError("Error: ${response.statusCode}");
      }
    } catch (e) {
      return ApiError(e.toString());
    }
  }

  static Future<ApiResult<SeriesModel>> getRelatedSeries(int id) async {
    try {
      final endpoint = ApiConstants.tvSimilarEndPoint.replaceAll(
        "%i",
        id.toString(),
      );
      Uri url = Uri.https(ApiConstants.baseUrl, endpoint, {
        'api_key': ApiConstants.apiKey,
      });
      var response = await http.get(url);
      var json = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiSuccess(SeriesModel.fromJson(json));
      } else {
        return ApiError("Error: ${response.statusCode}");
      }
    } catch (e) {
      return ApiError(e.toString());
    }
  }

  static Future<ApiResult<GenreResponse>> getSeriesGenres() async {
    try {
      Uri url = Uri.https(ApiConstants.baseUrl, ApiConstants.genreTvList, {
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

  static Future<ApiResult<SeriesModel>> _fetchSeries(
    String endpoint, {
    int page = 1,
  }) async {
    try {
      Uri url = Uri.https(ApiConstants.baseUrl, endpoint, {
        'api_key': ApiConstants.apiKey,
        'page': page.toString(),
      });
      var response = await http.get(url);
      var json = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiSuccess(SeriesModel.fromJson(json));
      } else {
        return ApiError("Error: ${response.statusCode}");
      }
    } catch (e) {
      return ApiError(e.toString());
    }
  }
}

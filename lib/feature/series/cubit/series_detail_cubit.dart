import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/core/network/api_result.dart';
import 'package:movie/feature/series/data/api/series_api_service.dart';
import 'package:movie/feature/series/data/model/series_detail_model.dart';
import 'package:movie/feature/series/data/model/series_model.dart';

abstract class SeriesDetailState {}

class SeriesDetailInitial extends SeriesDetailState {}

class SeriesDetailLoading<T> extends SeriesDetailState {}

class SeriesDetailSuccess<T> extends SeriesDetailState {
  final T data;
  SeriesDetailSuccess(this.data);
}

class SeriesDetailError<T> extends SeriesDetailState {
  final String error;
  SeriesDetailError(this.error);
}

class SeriesDetailCubit extends Cubit<SeriesDetailState> {
  SeriesDetailCubit() : super(SeriesDetailInitial());

  Future<void> getSeriesDetail(int id) async {
    emit(SeriesDetailLoading<SeriesDetailModel>());
    final result = await SeriesApiService.getSeriesDetails(id);
    if (result is ApiSuccess<SeriesDetailModel>) {
      emit(SeriesDetailSuccess<SeriesDetailModel>(result.data!));
    } else if (result is ApiError) {
      emit(SeriesDetailError<SeriesDetailModel>((result as ApiError).error));
    }
  }

  Future<void> getRelatedSeries(int id) async {
    emit(SeriesDetailLoading<SeriesModel>());
    final result = await SeriesApiService.getRelatedSeries(id);
    if (result is ApiSuccess<SeriesModel>) {
      emit(SeriesDetailSuccess<SeriesModel>(result.data!));
    } else if (result is ApiError) {
      emit(SeriesDetailError<SeriesModel>((result as ApiError).error));
    }
  }
}

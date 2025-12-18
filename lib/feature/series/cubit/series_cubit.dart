import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/core/models/genre_model.dart';
import 'package:movie/core/network/api_result.dart';
import 'package:movie/feature/series/data/api/series_api_service.dart';
import 'package:movie/feature/series/data/model/series_model.dart';

// State
class SeriesState {
  final List<Series> series;
  final List<Genre> genres;
  final bool isLoading;
  final String? error;
  final int page;
  final bool hasReachedMax;
  
  // Filters
  final String sortBy;
  final Genre? selectedGenre;
  final int? selectedYear;

  const SeriesState({
    this.series = const [],
    this.genres = const [],
    this.isLoading = false,
    this.error,
    this.page = 1,
    this.hasReachedMax = false,
    this.sortBy = 'popularity.desc',
    this.selectedGenre,
    this.selectedYear,
  });

  SeriesState copyWith({
    List<Series>? series,
    List<Genre>? genres,
    bool? isLoading,
    String? error,
    int? page,
    bool? hasReachedMax,
    String? sortBy,
    Genre? selectedGenre,
    int? selectedYear,
  }) {
    return SeriesState(
      series: series ?? this.series,
      genres: genres ?? this.genres,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      page: page ?? this.page,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      sortBy: sortBy ?? this.sortBy,
      selectedGenre: selectedGenre ?? this.selectedGenre,
      selectedYear: selectedYear ?? this.selectedYear,
    );
  }

  SeriesState updateFilter({
    String? sortBy,
    Genre? selectedGenre,
    int? selectedYear,
    bool clearGenre = false,
    bool clearYear = false,
  }) {
    return SeriesState(
      series: [],
      genres: this.genres,
      isLoading: true,
      error: null,
      page: 1,
      hasReachedMax: false,
      sortBy: sortBy ?? this.sortBy,
      selectedGenre: clearGenre ? null : (selectedGenre ?? this.selectedGenre),
      selectedYear: clearYear ? null : (selectedYear ?? this.selectedYear),
    );
  }
}

class SeriesCubit extends Cubit<SeriesState> {
  SeriesCubit() : super(const SeriesState());

  Future<void> init() async {
    loadGenres();
    loadSeries();
  }

  Future<void> loadGenres() async {
    final result = await SeriesApiService.getSeriesGenres();
    if (result is ApiSuccess<GenreResponse>) {
      emit(state.copyWith(genres: result.data?.genres ?? []));
    }
  }

  Future<void> loadSeries({bool reset = false}) async {
    if (state.isLoading && !reset) return;

    if (reset) {
       // Reset handled by state update mostly
    } else {
       emit(state.copyWith(isLoading: true));
    }

    final result = await SeriesApiService.discoverSeries(
      page: state.page,
      sortBy: state.sortBy,
      withGenres: state.selectedGenre?.id?.toString(),
      firstAirDateYear: state.selectedYear,
    );

    if (result is ApiSuccess<SeriesModel>) {
      final newSeries = result.data?.results ?? [];
      final hasReachedMax = state.page >= (result.data?.totalPages ?? 1);
      
      emit(state.copyWith(
        series: reset ? newSeries : [...state.series, ...newSeries],
        isLoading: false,
        page: state.page + 1,
        hasReachedMax: hasReachedMax,
      ));
    } else if (result is ApiError) {
      emit(state.copyWith(isLoading: false, error: (result as ApiError).error));
    }
  }

  void updateFilters({String? sortBy, Genre? genre, int? year, bool clearGenre = false, bool clearYear = false}) {
    emit(state.updateFilter(
      sortBy: sortBy,
      selectedGenre: genre,
      selectedYear: year,
      clearGenre: clearGenre,
      clearYear: clearYear
    ));
    loadSeries(reset: true);
  }
}

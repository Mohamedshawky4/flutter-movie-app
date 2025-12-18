import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/core/models/genre_model.dart';
import 'package:movie/core/network/api_result.dart';
import 'package:movie/feature/home/data/model/releases_movie_model.dart';
import 'package:movie/feature/movies/data/api/movie_api_service.dart';

// State
class MoviesState {
  final List<Results> movies;
  final List<Genre> genres;
  final bool isLoading;
  final String? error;
  final int page;
  final bool hasReachedMax;
  
  // Filters
  final String sortBy;
  final Genre? selectedGenre;
  final int? selectedYear;

  const MoviesState({
    this.movies = const [],
    this.genres = const [],
    this.isLoading = false,
    this.error,
    this.page = 1,
    this.hasReachedMax = false,
    this.sortBy = 'popularity.desc',
    this.selectedGenre,
    this.selectedYear,
  });

  MoviesState copyWith({
    List<Results>? movies,
    List<Genre>? genres,
    bool? isLoading,
    String? error,
    int? page,
    bool? hasReachedMax,
    String? sortBy,
    Genre? selectedGenre,
    int? selectedYear,
  }) {
    return MoviesState(
      movies: movies ?? this.movies,
      genres: genres ?? this.genres,
      isLoading: isLoading ?? this.isLoading,
      error: error, // Clear error on new state unless explicitly set? Or keep it? Usually clear.
      page: page ?? this.page,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      sortBy: sortBy ?? this.sortBy,
      selectedGenre: selectedGenre ?? this.selectedGenre, // specific setter logic might be needed if nullable
      selectedYear: selectedYear ?? this.selectedYear,
    );
  }
  
  // Helper to handle clearing filters if needed (passing null to copyWith usually ignores it)
  // For nullable fields, we might need a specific object wrapper or separate flags. 
  // For now, assuming if passed as null to copyWith it retains value, so we can't clear easily without explicit "clear" flag or distinct copyWith.
  // Simplified: `selectedGenre` can be updated.
  
  MoviesState updateFilter({
    String? sortBy,
    Genre? selectedGenre,
    int? selectedYear,
    bool clearGenre = false,
    bool clearYear = false,
  }) {
    return MoviesState(
      movies: [], // Reset movies on filter change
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

class MoviesCubit extends Cubit<MoviesState> {
  MoviesCubit() : super(const MoviesState());

  Future<void> init() async {
    loadGenres();
    loadMovies();
  }

  Future<void> loadGenres() async {
    final result = await MovieApiService.getMovieGenres();
    if (result is ApiSuccess<GenreResponse>) {
      emit(state.copyWith(genres: result.data?.genres ?? []));
    }
  }

  Future<void> loadMovies({bool reset = false}) async {
    // If we are already loading and it's not a reset (pagination), ignore.
    // If it is a reset (filter change), we want to proceed even if strictly "loading" state is set by updateFilter.
    // Actually, updateFilter sets isLoading=true.
    // So if reset=true, we ignore the isLoading check.
    if (state.isLoading && !reset) return;

    if (reset) {
       // logic handled by state update mostly, but we define it here explicitly if needed.
    } else {
       emit(state.copyWith(isLoading: true));
    }

    final result = await MovieApiService.discoverMovies(
      page: state.page,
      sortBy: state.sortBy,
      withGenres: state.selectedGenre?.id?.toString(),
      primaryReleaseYear: state.selectedYear,
    );

    if (result is ApiSuccess<ReleasesMovieModel>) {
      final newMovies = result.data?.results ?? [];
      final hasReachedMax = state.page >= (result.data?.totalPages ?? 1);
      
      emit(state.copyWith(
        movies: reset ? newMovies : [...state.movies, ...newMovies],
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
    // Pass reset: true to bypass the isLoading check and force fetch
    loadMovies(reset: true);
  }
}

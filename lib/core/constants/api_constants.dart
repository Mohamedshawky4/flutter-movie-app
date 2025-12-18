abstract class ApiConstants {
  static const String apiKey = '7674873fb28e24a6843319db78988edc';
  static const String baseUrl = 'api.themoviedb.org';
  static const String imagePath = 'https://image.tmdb.org/t/p/w500';

  // Movies
  static const String releaseEndPoint = "/3/movie/upcoming";
  static const String recommendedEndPoint = "/3/movie/top_rated";
  static const String topEndPoint = "/3/movie/popular";

  // Series (TV)
  static const String tvPopularEndPoint = "/3/tv/popular";
  static const String tvTopRatedEndPoint = "/3/tv/top_rated";
  static const String tvOnTheAirEndPoint = "/3/tv/on_the_air";
  static const String tvSimilarEndPoint = "/3/tv/%i/similar";

  // Discovery / Search with Filters
  static const String discoverMovie = "/3/discover/movie";
  static const String discoverTv = "/3/discover/tv";

  // Genres
  static const String genreMovieList = "/3/genre/movie/list";
  static const String genreTvList = "/3/genre/tv/list";

  // Details
  static const String movieDetails = "/3/movie";
  static const String tvDetails = "/3/tv";
}

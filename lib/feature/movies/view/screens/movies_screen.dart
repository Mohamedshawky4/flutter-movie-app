import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/core/dialogs/app_toasts.dart';
import 'package:movie/core/dialogs/loading_skeletonizer.dart';
import 'package:movie/core/widgets/filter_bottom_sheet.dart';
import 'package:movie/feature/details/view/screens/details_screen.dart';
import 'package:movie/feature/home/view/widgets/popular_movie_card.dart';
import 'package:movie/feature/movies/cubit/movies_cubit.dart';
import 'package:toastification/toastification.dart';

class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key});

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  late final MoviesCubit cubit;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    cubit = MoviesCubit()..init();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_isBottom) {
      cubit.loadMovies();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    cubit.close();
    super.dispose();
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return FilterBottomSheet(
          genres: cubit.state.genres,
          selectedSortBy: cubit.state.sortBy,
          selectedGenre: cubit.state.selectedGenre,
          selectedYear: cubit.state.selectedYear,
          onApply: (sortBy, genre, year) {
            cubit.updateFilters(sortBy: sortBy, genre: genre, year: year);
          },
          onClear: () {
            cubit.updateFilters(
              sortBy: 'popularity.desc', 
              genre: null, 
              year: null, 
              clearGenre: true, 
              clearYear: true
            );
            Navigator.pop(context);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Movies"),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () => _showFilterSheet(context),
            ),
          ],
        ),
        body: BlocBuilder<MoviesCubit, MoviesState>(
          builder: (context, state) {
            if (state.isLoading && state.movies.isEmpty) {
              return const LoadingWidgetSkeleton(); // Or a Grid Skeleton
            }
            if (state.movies.isEmpty && !state.isLoading && state.error == null) {
              return const Center(child: Text("No movies found"));
            }
            // If error and no movies
            if (state.error != null && state.movies.isEmpty) {
               return Center(child: Text(state.error!));
            }
            
            return GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.65,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: state.hasReachedMax
                  ? state.movies.length
                  : state.movies.length + 1,
              itemBuilder: (context, index) {
                if (index >= state.movies.length) {
                  return const Center(child: CircularProgressIndicator());
                }
                final movie = state.movies[index];
                return ItemMovieWidget(
                  posterPath: movie.posterPath,
                  onTap: () {
                    Navigator.pushNamed(context, DetailsScreen.routeName, arguments: movie.id);
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

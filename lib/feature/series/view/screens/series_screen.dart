import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/core/dialogs/loading_skeletonizer.dart';
import 'package:movie/core/widgets/filter_bottom_sheet.dart';
import 'package:movie/feature/home/view/widgets/popular_movie_card.dart';
import 'package:movie/feature/series/cubit/series_cubit.dart';
import 'package:movie/feature/series/view/screens/series_detail_screen.dart';

class SeriesScreen extends StatefulWidget {
  const SeriesScreen({super.key});

  @override
  State<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends State<SeriesScreen> {
  late final SeriesCubit cubit;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    cubit = SeriesCubit()..init();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_isBottom) {
      cubit.loadSeries();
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
          isMovie: false,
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
          title: const Text("Series"),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () => _showFilterSheet(context),
            ),
          ],
        ),
        body: BlocBuilder<SeriesCubit, SeriesState>(
          builder: (context, state) {
            if (state.isLoading && state.series.isEmpty) {
              return const LoadingWidgetSkeleton();
            }
            if (state.series.isEmpty && !state.isLoading && state.error == null) {
              return const Center(child: Text("No series found"));
            }
            if (state.error != null && state.series.isEmpty) {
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
                  ? state.series.length
                  : state.series.length + 1,
              itemBuilder: (context, index) {
                if (index >= state.series.length) {
                  return const Center(child: CircularProgressIndicator());
                }
                final series = state.series[index];
                return ItemMovieWidget(
                  posterPath: series.posterPath,
                  onTap: () {
                     Navigator.pushNamed(context, SeriesDetailScreen.routeName, arguments: series.id);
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

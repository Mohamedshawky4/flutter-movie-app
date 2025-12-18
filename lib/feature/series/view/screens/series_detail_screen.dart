import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:movie/core/constants/app_assets.dart';
import 'package:movie/core/constants/app_colors.dart';
import 'package:movie/core/constants/app_strings.dart';
import 'package:movie/core/dialogs/app_toasts.dart';
import 'package:movie/core/dialogs/loading_skeletonizer.dart';
import 'package:movie/feature/details/view/widgets/movie_banner_custom_widget.dart';
import 'package:movie/feature/details/view/widgets/movie_poster_title_custom_widget.dart';
import 'package:movie/feature/series/cubit/series_detail_cubit.dart';
import 'package:movie/feature/series/data/model/series_detail_model.dart';
import 'package:movie/feature/series/data/model/series_model.dart';
import 'package:movie/feature/series/view/widgets/series_details_status_custom_widget.dart';
import 'package:movie/feature/series/view/widgets/series_related_list_custom_widget.dart';
import 'package:movie/feature/series/view/widgets/series_seasons_list_custom_widget.dart';
import 'package:movie/feature/watch_list/cubit/watch_list_cubit.dart';
import 'package:movie/feature/watch_list/cubit/watch_list_state.dart';
import 'package:movie/feature/watch_list/data/models/watch_list_item_model.dart';
import 'package:toastification/toastification.dart';

class SeriesDetailScreen extends StatefulWidget {
  static const String routeName = '/series-detail';

  const SeriesDetailScreen({super.key});

  @override
  State<SeriesDetailScreen> createState() => _SeriesDetailScreenState();
}

class _SeriesDetailScreenState extends State<SeriesDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: null,
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.primary,
        toolbarHeight: 65,
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: SvgPicture.asset(AppIcons.back),
              onPressed: _onBackPressed,
            ),
            const Text(AppStrings.details),
            BlocBuilder<WatchListCubit, WatchListState>(
              builder: (context, state) {
                final saved = _isSeriesMarked(state);
                return IconButton(
                  icon: SvgPicture.asset(
                    saved ? AppIcons.saveFilled : AppIcons.save,
                    width: 24,
                    height: 24,
                    fit: BoxFit.cover,
                  ),
                  onPressed: state is WatchListLoading ? null : _onSavedPressed,
                );
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Banner
            _toHandleRepeatedBloc<SeriesDetailModel>(
              seriesDetailCubit,
              (state) => MovieBannerCustomWidget(
                rateValue: state.data.voteAverage ?? -1,
                backdropPath: state.data.backdropPath,
              ),
              loadingState: MovieBannerCustomWidget(loadingTemplate: true),
              errorState: (error) =>
                  MovieBannerCustomWidget(errorTemplate: true, errorMsg: error),
            ),
            // Poster & Title
            _toHandleRepeatedBloc<SeriesDetailModel>(
              seriesDetailCubit,
              (state) => MoviePosterTitleCustomWidget(
                title: state.data.name,
                posterUrl: state.data.posterPath,
              ),
              loadingState: MoviePosterTitleCustomWidget(loadingTemplate: true),
              errorState: (error) => MoviePosterTitleCustomWidget(
                errorTemplate: true,
                errorMsg: error,
              ),
            ),
            SizedBox(height: 16),
            // Status Info
            _toHandleRepeatedBloc<SeriesDetailModel>(
              seriesDetailCubit,
              (state) => SeriesDetailsStatusCustomWidget(
                seriesDetailModel: state.data,
              ),
              loadingState: SeriesDetailsStatusCustomWidget(
                loadingTemplate: true,
              ),
              errorState: (error) => SeriesDetailsStatusCustomWidget(
                errorTemplate: true,
                errorMsg: error,
              ),
            ),
            SizedBox(height: 12),
            // Seasons
            _toHandleRepeatedBloc<SeriesDetailModel>(
              seriesDetailCubit,
              (state) =>
                  SeriesSeasonsListCustomWidget(seasons: state.data.seasons),
              loadingState: SeriesSeasonsListCustomWidget(
                loadingTemplate: true,
              ),
              errorState: (error) => SeriesSeasonsListCustomWidget(
                errorTemplate: true,
                errorMsg: error,
              ),
            ),
            SizedBox(height: 12),
            // Related Series
            _toHandleRepeatedBloc<SeriesModel>(
              relatedSeriesCubit,
              (state) => SeriesRelatedListCustomWidget(
                results: state.data,
                onTap: _onRelatedSeriesPressed,
              ),
              loadingState: SeriesRelatedListCustomWidget(
                loadingTemplate: true,
              ),
              errorState: (error) => SeriesRelatedListCustomWidget(
                errorTemplate: true,
                errorMsg: error,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onBackPressed() {
    seriesDetailCubit.close();
    relatedSeriesCubit.close();
    Navigator.of(context).pop();
  }

  void _onSavedPressed() {
    if (seriesId == null) return;
    final seriesState = seriesDetailCubit.state;
    if (seriesState is! SeriesDetailSuccess<SeriesDetailModel>) {
      AppToast.showToast(
        context: context,
        title: AppStrings.watchList,
        description: AppStrings.saveMovieAfterLoad,
        type: ToastificationType.info,
      );
      return;
    }
    final watchListCubit = context.read<WatchListCubit>();
    final alreadySaved = watchListCubit.isMovieSaved(seriesId!);
    watchListCubit.toggleMovie(
      WatchListItemModel.fromSeriesDetails(seriesState.data),
    );
    AppToast.showToast(
      context: context,
      title: AppStrings.watchList,
      description: alreadySaved
          ? AppStrings.removedFromWatchList
          : AppStrings.addedToWatchList,
      type: ToastificationType.success,
    );
  }

  Widget _onErrorState(
    String errorMsg, {
    double height = 50,
    Widget? errorWidget,
  }) {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => AppToast.showToast(
        context: context,
        title: "Error",
        description: errorMsg,
        type: ToastificationType.error,
      ),
    );
    return errorWidget ??
        Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.grey[300],
          ),
          child: Center(child: Icon(Icons.image_not_supported_sharp)),
        );
  }

  Widget _toHandleRepeatedBloc<T>(
    SeriesDetailCubit? cubit,
    Widget Function(SeriesDetailSuccess<T>) onSuccessCallback, {
    Widget? loadingState,
    Widget Function(String)? errorState,
  }) {
    return BlocBuilder<SeriesDetailCubit, SeriesDetailState>(
      bloc: cubit,
      builder: (context, state) {
        if (state is SeriesDetailLoading<T>) {
          return loadingState ?? LoadingWidgetSkeleton();
        }
        if (state is SeriesDetailSuccess<T>) {
          return onSuccessCallback(state);
        }
        if (state is SeriesDetailError<T>) {
          return _onErrorState(
            state.error,
            errorWidget: errorState == null ? null : errorState(state.error),
          );
        }
        return Center(
          child: Text(
            "Unknown Error",
            style: Theme.of(context).textTheme.headlineLarge,
          ),
        );
      },
    );
  }

  void _onRelatedSeriesPressed(int seriesId) {
    Navigator.of(
      context,
    ).pushNamed(SeriesDetailScreen.routeName, arguments: seriesId);
  }

  bool _isSeriesMarked(WatchListState state) {
    if (seriesId == null) {
      return false;
    }
    if (state is WatchListLoaded) {
      return state.contains(seriesId!);
    }
    if (state is WatchListLoading) {
      return context.read<WatchListCubit>().isMovieSaved(seriesId!);
    }
    return false;
  }

  late SeriesDetailCubit seriesDetailCubit;
  late SeriesDetailCubit relatedSeriesCubit;
  int? seriesId;

  @override
  void initState() {
    super.initState();
    seriesDetailCubit = SeriesDetailCubit();
    relatedSeriesCubit = SeriesDetailCubit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is int && args != seriesId) {
        setState(() {
          seriesId = args;
        });
        seriesDetailCubit.getSeriesDetail(args);
        relatedSeriesCubit.getRelatedSeries(args);
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
    seriesDetailCubit.close();
    relatedSeriesCubit.close();
  }
}

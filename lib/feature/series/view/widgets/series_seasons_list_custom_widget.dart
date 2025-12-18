import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:movie/core/constants/api_constants.dart';
import 'package:movie/core/dialogs/loading_skeletonizer.dart';
import 'package:movie/feature/series/data/model/series_detail_model.dart';

class SeriesSeasonsListCustomWidget extends StatefulWidget {
  const SeriesSeasonsListCustomWidget({
    super.key,
    this.seasons,
    this.loadingTemplate = false,
    this.errorTemplate = false,
    this.errorMsg = "",
  });

  final bool loadingTemplate;
  final bool errorTemplate;
  final String errorMsg;
  final List<Seasons>? seasons;

  @override
  State<SeriesSeasonsListCustomWidget> createState() =>
      _SeriesSeasonsListCustomWidgetState();
}

class _SeriesSeasonsListCustomWidgetState
    extends State<SeriesSeasonsListCustomWidget> {
  @override
  Widget build(BuildContext context) {
    Widget? targetWidget;
    if (widget.loadingTemplate) {
      targetWidget = _loadingTemplate(context, Random().nextInt(3) + 2);
    }
    if (widget.errorTemplate) {
      targetWidget = _errorTemplate();
    }
    return _widgetBody(targetWidget ?? _finishTemplate());
  }

  Widget _finishTemplate() {
    final seasons = widget.seasons ?? [];
    return Wrap(
      spacing: 8,
      children: seasons
          .where((ele) => ele.posterPath != null)
          .map((ele) => _imageCard(ele.posterPath!, ele.name ?? ""))
          .toList(),
    );
  }

  Widget _imageCard(String imageUrl, String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      width: MediaQuery.of(context).size.width / 3 - 12,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 100 / 146,
              child: CachedNetworkImage(
                imageUrl: "${ApiConstants.imagePath}$imageUrl",
                fit: BoxFit.cover,
                placeholder: (context, url) => _loadingTemplate(context),
                errorWidget: (_, __, ___) => _errorTemplate(),
              ),
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _widgetBody(Widget child) => Padding(
    padding: const EdgeInsets.only(left: 12, bottom: 8),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Seasons", style: Theme.of(context).textTheme.titleLarge),
        SizedBox(height: 12),
        child,
      ],
    ),
  );

  Widget _loadingTemplate(BuildContext context, [int len = 1]) => Wrap(
    spacing: 8,
    children: List.generate(
      len,
      (indx) => LoadingWidgetSkeleton(
        itemHeight: 150,
        itemCount: 1,
        padding: EdgeInsets.zero,
        itemWidth: (MediaQuery.of(context).size.width / 3) - 12,
        borderRadius: BorderRadius.circular(16),
        margin: EdgeInsets.only(bottom: 18),
      ),
    ),
  );
  Widget _errorTemplate() => Wrap(
    spacing: 8,
    children: List.generate(
      Random().nextInt(10),
      (index) => _imageCard("", "Unknown"),
    ),
  );
}

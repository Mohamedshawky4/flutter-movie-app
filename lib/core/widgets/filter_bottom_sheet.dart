import 'package:flutter/material.dart';
import 'package:movie/core/models/genre_model.dart';
import 'package:movie/core/utils/app_theme.dart';

class FilterBottomSheet extends StatefulWidget {
  final List<Genre> genres;
  final String selectedSortBy;
  final Genre? selectedGenre;
  final int? selectedYear;
  final Function(String? sortBy, Genre? genre, int? year) onApply;
  final VoidCallback onClear;
  final bool isMovie; // To decide year range or phrasing if needed

  const FilterBottomSheet({
    super.key,
    required this.genres,
    required this.selectedSortBy,
    required this.selectedGenre,
    required this.selectedYear,
    required this.onApply,
    required this.onClear,
    this.isMovie = true,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late String _sortBy;
  Genre? _genre;
  int? _year;

  final Map<String, String> _sortOptions = {
    'popularity.desc': 'Popularity Descending',
    'popularity.asc': 'Popularity Ascending',
    'vote_average.desc': 'Rating Descending',
    'vote_average.asc': 'Rating Ascending',
    'primary_release_date.desc': 'Release Date Descending',
    'primary_release_date.asc': 'Release Date Ascending',
  };
  
  // Adjusted for TV
  final Map<String, String> _tvSortOptions = {
    'popularity.desc': 'Popularity Descending',
    'popularity.asc': 'Popularity Ascending',
    'vote_average.desc': 'Rating Descending',
    'vote_average.asc': 'Rating Ascending',
    'first_air_date.desc': 'First Air Date Descending',
    'first_air_date.asc': 'First Air Date Ascending',
  };

  @override
  void initState() {
    super.initState();
    _sortBy = widget.selectedSortBy;
    _genre = widget.selectedGenre;
    _year = widget.selectedYear;
  }

  @override
  Widget build(BuildContext context) {
    // Generate years list (e.g., last 50 years)
    final currentYear = DateTime.now().year;
    final years = List<int>.generate(50, (index) => currentYear - index);
    
    final sortOptions = widget.isMovie ? _sortOptions : _tvSortOptions;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Filters", style: Theme.of(context).textTheme.titleMedium),
              TextButton(
                onPressed: widget.onClear,
                child: const Text("Clear All"),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 10),
          Text("Sort By", style: Theme.of(context).textTheme.labelMedium),
          DropdownButton<String>(
            value: sortOptions.containsKey(_sortBy) ? _sortBy : sortOptions.keys.first,
            isExpanded: true,
            items: sortOptions.entries.map((e) {
              return DropdownMenuItem<String>(
                value: e.key,
                child: Text(e.value),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                _sortBy = val ?? _sortBy;
              });
            },
          ),
          const SizedBox(height: 20),
          Text("Genre", style: Theme.of(context).textTheme.labelMedium),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: widget.genres.map((g) {
                final isSelected = _genre?.id == g.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0, top: 8.0),
                  child: ChoiceChip(
                    label: Text(g.name ?? ""),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _genre = selected ? g : null;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          Text("Year", style: Theme.of(context).textTheme.labelMedium),
           DropdownButton<int>(
            hint: const Text("Select Year"),
            value: _year,
            isExpanded: true,
            items: years.map((y) {
              return DropdownMenuItem<int>(
                value: y,
                child: Text(y.toString()),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                _year = val;
              });
            },
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onApply(_sortBy, _genre, _year);
                Navigator.pop(context);
              },
              child: const Text("Apply Filters"),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

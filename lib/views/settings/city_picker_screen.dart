import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../services/city_search_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/constants.dart';

/// Searchable worldwide city picker (offline muslim_data_flutter DB).
class CityPickerScreen extends StatefulWidget {
  const CityPickerScreen({super.key, this.selectedCityId});

  final String? selectedCityId;

  @override
  State<CityPickerScreen> createState() => _CityPickerScreenState();
}

class _CityPickerScreenState extends State<CityPickerScreen> {
  final _search = CitySearchService();
  final _controller = TextEditingController();
  Timer? _debounce;
  List<CityLocation> _results = popularCities;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      unawaited(_runSearch(value));
    });
  }

  Future<void> _runSearch(String query) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await _search.search(query);
      if (!mounted) return;
      setState(() {
        _results = results;
        _loading = false;
        if (results.isEmpty) {
          _error = AppLocalizations.of(context).citySearchEmpty;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _results = _search.searchPopular(query);
        _loading = false;
        _error = AppLocalizations.of(context).citySearchOffline;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.selectCity),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.heroGradient),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.searchCityHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          _onQueryChanged('');
                          setState(() {});
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onChanged: (v) {
                setState(() {});
                _onQueryChanged(v);
              },
              onSubmitted: _runSearch,
            ),
          ),
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(
                _error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                _controller.text.trim().length < 2
                    ? l10n.popularCities
                    : l10n.searchResults,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: _results.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final city = _results[index];
                final selected = city.id == widget.selectedCityId;
                return ListTile(
                  leading: Icon(
                    selected ? Icons.check_circle : Icons.location_city_outlined,
                    color: selected
                        ? Theme.of(context).colorScheme.secondary
                        : null,
                  ),
                  title: Text(city.name),
                  subtitle: Text(
                    [
                      if (city.country.isNotEmpty) city.country,
                      if (city.hasFixedPrayerTime) 'Fixed timetable',
                    ].join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  selected: selected,
                  onTap: () => Navigator.pop(context, city),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

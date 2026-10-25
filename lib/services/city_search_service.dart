import 'package:flutter/foundation.dart';
import 'package:muslim_data_flutter/muslim_data_flutter.dart';

import '../utils/constants.dart';

/// Offline worldwide city search via muslim_data_flutter.
class CitySearchService {
  CitySearchService({MuslimRepository? repository})
      : _repo = repository ?? MuslimRepository();

  final MuslimRepository _repo;

  /// Filters the bundled popular list (instant, no DB round-trip).
  List<CityLocation> searchPopular(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return popularCities;
    return popularCities
        .where(
          (c) =>
              c.name.toLowerCase().contains(q) ||
              c.country.toLowerCase().contains(q) ||
              c.id.contains(q),
        )
        .toList();
  }

  /// Searches the offline muslim_data DB; falls back to popular list.
  Future<List<CityLocation>> search(String query) async {
    final q = query.trim();
    if (q.length < 2) return searchPopular(q);

    try {
      final locations = await _repo.searchLocations(locationName: q);
      if (locations.isEmpty) {
        debugPrint('CitySearchService: no DB hits for "$q"');
        return searchPopular(q);
      }

      return locations
          .map(
            (loc) => CityLocation(
              id: 'muslim_${loc.id}',
              name: loc.name,
              latitude: loc.latitude,
              longitude: loc.longitude,
              country: loc.countryName,
              countryCode: loc.countryCode,
              displayName: '${loc.name}, ${loc.countryName}',
              muslimLocationId: loc.id,
              hasFixedPrayerTime: loc.hasFixedPrayerTime,
            ),
          )
          .toList();
    } catch (e) {
      debugPrint('CitySearchService search failed: $e');
      return searchPopular(q);
    }
  }

  void dispose() {}
}

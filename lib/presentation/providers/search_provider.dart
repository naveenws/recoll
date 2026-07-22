import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/item_model.dart';
import '../../domain/models/location_model.dart';
import 'item_provider.dart';
import 'location_provider.dart';

class SearchResult {
  final List<ItemModel> items;
  final List<LocationModel> locations;

  const SearchResult({
    this.items = const [],
    this.locations = const [],
  });

  bool get isEmpty => items.isEmpty && locations.isEmpty;
  int get totalCount => items.length + locations.length;
}

final globalSearchQueryProvider = StateProvider<String>((ref) => '');

final globalSearchResultProvider = Provider<SearchResult>((ref) {
  final query = ref.watch(globalSearchQueryProvider).trim().toLowerCase();
  final itemState = ref.watch(itemProvider);
  final locationState = ref.watch(locationProvider);

  if (query.isEmpty) {
    return const SearchResult();
  }

  final matchedItems = itemState.items.where((item) {
    return item.name.toLowerCase().contains(query) ||
        item.locationName.toLowerCase().contains(query) ||
        item.category.label.toLowerCase().contains(query) ||
        (item.notes != null && item.notes!.toLowerCase().contains(query));
  }).toList();

  final matchedLocations = locationState.locations.where((loc) {
    return loc.name.toLowerCase().contains(query);
  }).toList();

  return SearchResult(
    items: matchedItems,
    locations: matchedLocations,
  );
});

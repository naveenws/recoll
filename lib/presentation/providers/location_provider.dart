import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../data/repositories/location_repository.dart';
import '../../domain/models/location_model.dart';

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  return LocationRepository();
});

class LocationState {
  final List<LocationModel> locations;
  final bool isLoading;
  final String? error;
  final LocationSortMode sortMode;
  final String searchQuery;

  const LocationState({
    this.locations = const [],
    this.isLoading = false,
    this.error,
    this.sortMode = LocationSortMode.alphabetical,
    this.searchQuery = '',
  });

  LocationState copyWith({
    List<LocationModel>? locations,
    bool? isLoading,
    String? error,
    LocationSortMode? sortMode,
    String? searchQuery,
  }) {
    return LocationState(
      locations: locations ?? this.locations,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      sortMode: sortMode ?? this.sortMode,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  List<LocationModel> get filteredAndSortedLocations {
    List<LocationModel> list = locations;

    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list.where((loc) => loc.name.toLowerCase().contains(q)).toList();
    }

    switch (sortMode) {
      case LocationSortMode.alphabetical:
        list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case LocationSortMode.recent:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case LocationSortMode.mostUsed:
        list.sort((a, b) => b.itemCount.compareTo(a.itemCount));
        break;
      case LocationSortMode.favorites:
        list.sort((a, b) {
          if (a.isFavorite == b.isFavorite) {
            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          }
          return a.isFavorite ? -1 : 1;
        });
        break;
    }

    return list;
  }
}

final locationProvider =
    StateNotifierProvider<LocationNotifier, LocationState>((ref) {
  final repo = ref.watch(locationRepositoryProvider);
  return LocationNotifier(repo);
});

class LocationNotifier extends StateNotifier<LocationState> {
  final LocationRepository _repository;

  LocationNotifier(this._repository) : super(const LocationState()) {
    loadLocations();
  }

  Future<void> loadLocations() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final locations = await _repository.getAllLocations();
      state = state.copyWith(locations: locations, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<LocationModel?> createLocation(String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return null;

    // Check duplicate ignoring case
    final exists = state.locations.any(
      (loc) => loc.name.trim().toLowerCase() == trimmedName.toLowerCase(),
    );

    if (exists) {
      throw Exception('Location already exists.');
    }

    final newLocation = LocationModel(
      id: const Uuid().v4(),
      name: trimmedName,
      isFavorite: false,
      createdAt: DateTime.now(),
      itemCount: 0,
    );

    await _repository.insertLocation(newLocation);
    await loadLocations();
    return newLocation;
  }

  Future<void> renameLocation(String id, String newName) async {
    final trimmedName = newName.trim();
    if (trimmedName.isEmpty) return;

    final exists = state.locations.any(
      (loc) => loc.id != id && loc.name.trim().toLowerCase() == trimmedName.toLowerCase(),
    );

    if (exists) {
      throw Exception('Location already exists.');
    }

    final existing = state.locations.firstWhere((loc) => loc.id == id);
    final updated = existing.copyWith(name: trimmedName);
    await _repository.updateLocation(updated);
    await loadLocations();
  }

  Future<void> deleteLocation(String id) async {
    await _repository.deleteLocation(id);
    await loadLocations();
  }

  Future<void> toggleFavorite(String id) async {
    final existing = state.locations.firstWhere((loc) => loc.id == id);
    final newFav = !existing.isFavorite;
    await _repository.toggleFavorite(id, newFav);
    await loadLocations();
  }

  void setSortMode(LocationSortMode mode) {
    state = state.copyWith(sortMode: mode);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/services/image_storage_service.dart';
import '../../data/repositories/history_repository.dart';
import '../../data/repositories/item_repository.dart';
import '../../domain/models/item_model.dart';
import '../../domain/models/movement_history_model.dart';
import 'location_provider.dart';

final itemRepositoryProvider = Provider<ItemRepository>((ref) {
  return ItemRepository();
});

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return HistoryRepository();
});

class ItemState {
  final List<ItemModel> items;
  final bool isLoading;
  final String? error;
  final ItemCategory? selectedCategory;
  final String? selectedLocationId;
  final String searchQuery;
  final ItemSortMode sortMode;

  const ItemState({
    this.items = const [],
    this.isLoading = false,
    this.error,
    this.selectedCategory,
    this.selectedLocationId,
    this.searchQuery = '',
    this.sortMode = ItemSortMode.recent,
  });

  ItemState copyWith({
    List<ItemModel>? items,
    bool? isLoading,
    String? error,
    ItemCategory? selectedCategory,
    bool clearCategory = false,
    String? selectedLocationId,
    bool clearLocation = false,
    String? searchQuery,
    ItemSortMode? sortMode,
  }) {
    return ItemState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selectedCategory: clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      selectedLocationId: clearLocation ? null : (selectedLocationId ?? this.selectedLocationId),
      searchQuery: searchQuery ?? this.searchQuery,
      sortMode: sortMode ?? this.sortMode,
    );
  }

  List<ItemModel> get filteredAndSortedItems {
    List<ItemModel> list = items;

    if (selectedCategory != null) {
      list = list.where((item) => item.category == selectedCategory).toList();
    }

    if (selectedLocationId != null && selectedLocationId!.isNotEmpty) {
      list = list.where((item) => item.locationId == selectedLocationId).toList();
    }

    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list.where((item) {
        return item.name.toLowerCase().contains(q) ||
            item.locationName.toLowerCase().contains(q) ||
            item.category.label.toLowerCase().contains(q);
      }).toList();
    }

    switch (sortMode) {
      case ItemSortMode.recent:
        list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;
      case ItemSortMode.alphabetical:
        list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case ItemSortMode.category:
        list.sort((a, b) => a.category.label.compareTo(b.category.label));
        break;
      case ItemSortMode.favorites:
        list.sort((a, b) {
          if (a.isFavorite == b.isFavorite) {
            return b.updatedAt.compareTo(a.updatedAt);
          }
          return a.isFavorite ? -1 : 1;
        });
        break;
    }

    return list;
  }
}

final itemProvider = StateNotifierProvider<ItemNotifier, ItemState>((ref) {
  final itemRepo = ref.watch(itemRepositoryProvider);
  final historyRepo = ref.watch(historyRepositoryProvider);
  return ItemNotifier(itemRepo, historyRepo, ref);
});

class ItemNotifier extends StateNotifier<ItemState> {
  final ItemRepository _itemRepository;
  final HistoryRepository _historyRepository;
  final Ref _ref;

  ItemNotifier(this._itemRepository, this._historyRepository, this._ref)
      : super(const ItemState()) {
    loadItems();
  }

  Future<void> loadItems() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final items = await _itemRepository.getAllItems();
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<ItemModel> addItem({
    required String name,
    required ItemCategory category,
    required String locationId,
    required String locationName,
    String? imagePath,
    String? notes,
    DateTime? reminderTime,
  }) async {
    final itemId = const Uuid().v4();
    final now = DateTime.now();

    final newItem = ItemModel(
      id: itemId,
      name: name.trim(),
      category: category,
      locationId: locationId,
      locationName: locationName,
      imagePath: imagePath,
      notes: notes?.trim(),
      reminderTime: reminderTime,
      isFavorite: false,
      createdAt: now,
      updatedAt: now,
    );

    await _itemRepository.insertItem(newItem);

    final initialHistory = MovementHistoryModel(
      id: const Uuid().v4(),
      itemId: itemId,
      fromLocationName: 'Added Item',
      toLocationName: locationName,
      movedAt: now,
      notes: 'Initial location set upon item creation',
    );
    await _historyRepository.insertHistoryRecord(initialHistory);

    if (reminderTime != null) {
      final notifId = itemId.hashCode;
      await NotificationService.instance.scheduleNotification(
        id: notifId,
        title: 'Reminder: ${newItem.name}',
        body: 'Stored at ${newItem.locationName}',
        scheduledDate: reminderTime,
      );
    }

    await loadItems();
    _ref.read(locationProvider.notifier).loadLocations();
    return newItem;
  }

  Future<void> updateItem(ItemModel item) async {
    final updated = item.copyWith(updatedAt: DateTime.now());
    await _itemRepository.updateItem(updated);

    if (updated.reminderTime != null) {
      final notifId = updated.id.hashCode;
      await NotificationService.instance.scheduleNotification(
        id: notifId,
        title: 'Reminder: ${updated.name}',
        body: 'Stored at ${updated.locationName}',
        scheduledDate: updated.reminderTime!,
      );
    }

    await loadItems();
    _ref.read(locationProvider.notifier).loadLocations();
  }

  Future<void> moveItem({
    required String itemId,
    required String newLocationId,
    required String newLocationName,
    String? notes,
  }) async {
    final item = await _itemRepository.getItemById(itemId);
    if (item == null) return;

    final oldLocationName = item.locationName;
    final now = DateTime.now();

    final updatedItem = item.copyWith(
      locationId: newLocationId,
      locationName: newLocationName,
      updatedAt: now,
    );

    await _itemRepository.updateItem(updatedItem);

    final movementHistory = MovementHistoryModel(
      id: const Uuid().v4(),
      itemId: itemId,
      fromLocationName: oldLocationName.isNotEmpty ? oldLocationName : 'Unknown Location',
      toLocationName: newLocationName,
      movedAt: now,
      notes: notes,
    );
    await _historyRepository.insertHistoryRecord(movementHistory);

    await loadItems();
    _ref.read(locationProvider.notifier).loadLocations();
  }

  Future<void> deleteItem(String itemId) async {
    final item = await _itemRepository.getItemById(itemId);
    if (item != null) {
      if (item.imagePath != null) {
        await ImageStorageService.instance.deleteImage(item.imagePath);
      }
      await NotificationService.instance.cancelNotification(itemId.hashCode);
    }

    await _itemRepository.deleteItem(itemId);
    await loadItems();
    _ref.read(locationProvider.notifier).loadLocations();
  }

  Future<void> toggleFavorite(String itemId) async {
    final item = state.items.firstWhere((i) => i.id == itemId);
    final newFav = !item.isFavorite;
    await _itemRepository.toggleFavorite(itemId, newFav);
    await loadItems();
  }

  void setSelectedCategory(ItemCategory? category) {
    state = state.copyWith(
      selectedCategory: category,
      clearCategory: category == null,
    );
  }

  void setSelectedLocation(String? locationId) {
    state = state.copyWith(
      selectedLocationId: locationId,
      clearLocation: locationId == null,
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setSortMode(ItemSortMode mode) {
    state = state.copyWith(sortMode: mode);
  }
}

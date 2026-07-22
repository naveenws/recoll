import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_routes.dart';
import '../../providers/item_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/item_card.dart';

class ItemsListScreen extends ConsumerWidget {
  const ItemsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final itemState = ref.watch(itemProvider);
    final itemNotifier = ref.read(itemProvider.notifier);

    final filteredItems = itemState.filteredAndSortedItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Stored Items'),
        actions: [
          PopupMenuButton<ItemSortMode>(
            icon: const Icon(Icons.sort_rounded),
            tooltip: 'Sort Items',
            onSelected: (mode) {
              itemNotifier.setSortMode(mode);
            },
            itemBuilder: (context) => ItemSortMode.values.map((mode) {
              return PopupMenuItem<ItemSortMode>(
                value: mode,
                child: Row(
                  children: [
                    Icon(
                      itemState.sortMode == mode
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(mode.label),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Input Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Filter items by name or location...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: itemState.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => itemNotifier.setSearchQuery(''),
                      )
                    : null,
              ),
              onChanged: (query) => itemNotifier.setSearchQuery(query),
            ),
          ),

          // Category Chips Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: itemState.selectedCategory == null,
                  onSelected: (_) => itemNotifier.setSelectedCategory(null),
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: itemState.selectedCategory == null
                        ? Colors.white
                        : theme.textTheme.bodyMedium?.color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                ...ItemCategory.values.map((cat) {
                  final isSelected = itemState.selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: Icon(
                        cat.icon,
                        size: 16,
                        color: isSelected ? Colors.white : AppColors.primary,
                      ),
                      label: Text(cat.label),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : theme.textTheme.bodyMedium?.color,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (_) {
                        if (isSelected) {
                          itemNotifier.setSelectedCategory(null);
                        } else {
                          itemNotifier.setSelectedCategory(cat);
                        }
                      },
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Items List View
          Expanded(
            child: itemState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredItems.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.search_off_rounded,
                        title: 'No Items Found',
                        description: itemState.searchQuery.isNotEmpty
                            ? 'No items matching "${itemState.searchQuery}"'
                            : 'No items in this category yet.',
                        buttonLabel: 'Add New Item',
                        onButtonPressed: () {
                          context.push(AppRoutes.addItem);
                        },
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          return ItemCard(item: filteredItems[index]);
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

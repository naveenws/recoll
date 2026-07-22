import 'package:flutter/material.dart';

enum ItemCategory {
  documents('Documents', Icons.description_outlined),
  electronics('Electronics', Icons.devices_outlined),
  keys('Keys', Icons.key_outlined),
  books('Books', Icons.menu_book_outlined),
  medicine('Medicine', Icons.medication_outlined),
  accessories('Accessories', Icons.watch_outlined),
  clothing('Clothing', Icons.checkroom_outlined),
  others('Others', Icons.inventory_2_outlined);

  final String label;
  final IconData icon;

  const ItemCategory(this.label, this.icon);

  static ItemCategory fromString(String categoryStr) {
    return ItemCategory.values.firstWhere(
      (cat) => cat.label.toLowerCase() == categoryStr.toLowerCase(),
      orElse: () => ItemCategory.others,
    );
  }
}

enum LocationSortMode {
  recent('Recent'),
  mostUsed('Most Used'),
  alphabetical('Alphabetical'),
  favorites('Favorites');

  final String label;
  const LocationSortMode(this.label);
}

enum ItemSortMode {
  recent('Recent'),
  alphabetical('Alphabetical'),
  category('Category'),
  favorites('Favorites');

  final String label;
  const ItemSortMode(this.label);
}

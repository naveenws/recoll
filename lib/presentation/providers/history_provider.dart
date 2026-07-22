import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/movement_history_model.dart';
import 'item_provider.dart';

final itemHistoryProvider =
    FutureProvider.family<List<MovementHistoryModel>, String>((ref, itemId) async {
  final historyRepo = ref.watch(historyRepositoryProvider);
  return await historyRepo.getHistoryForItem(itemId);
});

class MovementHistoryModel {
  final String id;
  final String itemId;
  final String fromLocationName;
  final String toLocationName;
  final DateTime movedAt;
  final String? notes;

  const MovementHistoryModel({
    required this.id,
    required this.itemId,
    required this.fromLocationName,
    required this.toLocationName,
    required this.movedAt,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'item_id': itemId,
      'from_location_name': fromLocationName,
      'to_location_name': toLocationName,
      'moved_at': movedAt.toIso8601String(),
      'notes': notes,
    };
  }

  factory MovementHistoryModel.fromMap(Map<String, dynamic> map) {
    return MovementHistoryModel(
      id: map['id'] as String,
      itemId: map['item_id'] as String,
      fromLocationName: map['from_location_name'] as String,
      toLocationName: map['to_location_name'] as String,
      movedAt: DateTime.parse(map['moved_at'] as String),
      notes: map['notes'] as String?,
    );
  }
}

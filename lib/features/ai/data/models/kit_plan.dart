// Owner: M3.
import '../../../discovery/data/models/starter_item.dart';

/// One thing in a planned kit, with the listings the AI thinks fit it.
class PlannedItem {
  /// Creates the item.
  PlannedItem({required this.item, required this.listingIds});

  final StarterItem item; // its price is an estimate
  final List<String> listingIds; // best first, often empty

  /// Builds the item from the Edge Function's answer.
  factory PlannedItem.fromMap(Map<String, dynamic> map) {
    return PlannedItem(
      item: StarterItem.fromMap(map),
      listingIds: [
        for (final id in map['listing_ids'] as List? ?? []) id as String,
      ],
    );
  }

  /// Turns the item into a map.
  Map<String, dynamic> toMap() {
    return {...item.toMap(), 'listing_ids': listingIds};
  }
}

/// A starter kit planned by the AI for one person.
class KitPlan {
  /// Creates the plan.
  KitPlan({required this.advice, required this.items});

  final String advice; // may be empty
  final List<PlannedItem> items;

  /// Builds the plan from the Edge Function's answer.
  factory KitPlan.fromMap(Map<String, dynamic> map) {
    return KitPlan(
      advice: map['advice'] as String? ?? '',
      items: [
        for (final item in map['items'] as List)
          PlannedItem.fromMap(Map<String, dynamic>.from(item as Map)),
      ],
    );
  }

  /// Turns the plan into a map.
  Map<String, dynamic> toMap() {
    return {
      'advice': advice,
      'items': [for (final item in items) item.toMap()],
    };
  }
}

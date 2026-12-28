// Owner: M3.
/// One material or tool on a checklist.
class ChecklistItem {
  /// The longest name an item can have.
  static const maxName = 80;

  /// Creates an item. [id] is null until it is saved for the first time.
  ChecklistItem({
    this.id,
    required this.name,
    this.estPrice,
    this.essential = true,
    this.done = false,
    this.listingId,
  });

  final int? id;
  final String name;
  final double? estPrice; // EGP, an estimate and not a real price
  final bool essential; // false means "nice to have"
  final bool done;
  final String? listingId; // a marketplace listing that matched it

  /// Returns a copy that is checked off or not.
  ChecklistItem withDone(bool value) {
    return ChecklistItem(
      id: id,
      name: name,
      estPrice: estPrice,
      essential: essential,
      done: value,
      listingId: listingId,
    );
  }

  /// Builds an item from a row. SQLite has no booleans: 1 is true, 0 is false.
  factory ChecklistItem.fromMap(Map<String, dynamic> map) {
    return ChecklistItem(
      id: map['id'] as int,
      name: map['name'] as String,
      estPrice: (map['est_price'] as num?)?.toDouble(),
      essential: map['essential'] == 1,
      done: map['done'] == 1,
      listingId: map['listing_id'] as String?,
    );
  }

  /// Turns the item into a row, without its id and checklist.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'est_price': estPrice,
      'essential': essential ? 1 : 0,
      'done': done ? 1 : 0,
      'listing_id': listingId,
    };
  }
}

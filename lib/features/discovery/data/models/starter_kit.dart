// Owner: M3.
import '../../../marketplace/data/models/listing.dart';
import 'starter_item.dart';

/// One line of a starter kit: what is needed and the listing that covers it.
/// Built in the app, never stored, so it has no fromMap or toMap.
class KitLine {
  /// Creates a line. [listing] is null when nothing on the marketplace fits.
  KitLine({required this.item, this.listing});

  final StarterItem item;
  final Listing? listing;

  /// What this line costs: the listing's price, or 0 if it is not found yet.
  double get price => listing?.price ?? 0;
}

/// The items needed to start a hobby, matched to real listings within a budget.
/// Built in the app, never stored, so it has no fromMap or toMap.
class StarterKit {
  /// Creates a kit.
  StarterKit({
    required this.hobbyId,
    required this.budget,
    required this.lines,
    this.advice = '',
    this.isPlanned = false,
  });

  final String hobbyId;
  final double budget; // EGP
  final List<KitLine> lines;
  final String advice; // from the planner, may be empty
  final bool isPlanned; // true when the AI planned it

  /// The lines with a listing.
  List<KitLine> get found => [
        for (final line in lines)
          if (line.listing != null) line,
      ];

  /// The lines still missing a listing.
  List<KitLine> get missing => [
        for (final line in lines)
          if (line.listing == null) line,
      ];

  /// The total price of the listings in the kit.
  double get total {
    var sum = 0.0;
    for (final line in found) {
      sum += line.price;
    }
    return sum;
  }

  /// What the essential items cost by their estimates.
  double get essentialEstimate {
    var sum = 0.0;
    for (final line in lines) {
      if (line.item.essential) sum += line.item.estPrice;
    }
    return sum;
  }

  /// What is left of the budget.
  double get left => budget - total;
}

// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ai/data/models/hobby_answers.dart';
import '../../../ai/data/models/kit_plan.dart';
import '../../../ai/presentation/providers/ai_providers.dart';
import '../../../marketplace/data/models/listing.dart';
import '../../../marketplace/presentation/providers/current_user_provider.dart';
import '../../../marketplace/presentation/providers/marketplace_repository_provider.dart';
import '../../data/models/starter_kit.dart';

/// The kit planned by the AI. Null until "Plan my kit" is pressed.
final kitPlannerProvider =
    AsyncNotifierProvider.autoDispose<KitPlannerNotifier, StarterKit?>(
  KitPlannerNotifier.new,
  retry: (count, error) => null,
);

/// Turns [plan] into a kit. The AI only suggests which listings fit; the
/// listing itself, with its price, always comes from [available]. An id that
/// isn't there is ignored, and the found items stay within [budget].
StarterKit kitFromPlan(
  KitPlan plan,
  List<Listing> available, {
  required String hobbyId,
  required double budget,
}) {
  final byId = {for (final listing in available) listing.id: listing};
  var left = budget;
  final ordered = [
    for (final planned in plan.items)
      if (planned.item.essential) planned,
    for (final planned in plan.items)
      if (!planned.item.essential) planned,
  ];
  final lines = <KitLine>[];
  for (final planned in ordered) {
    Listing? pick;
    for (final id in planned.listingIds) {
      final listing = byId[id];
      final price = listing?.price;
      if (listing == null || price == null || price > left) continue;
      pick = byId.remove(id); // one listing covers one item only
      left -= price;
      break;
    }
    lines.add(KitLine(item: planned.item, listing: pick));
  }
  return StarterKit(
    hobbyId: hobbyId,
    budget: budget,
    lines: lines,
    advice: plan.advice,
    isPlanned: true,
  );
}

/// Asks for a plan and matches it to the marketplace.
class KitPlannerNotifier extends AsyncNotifier<StarterKit?> {
  /// Nothing is planned yet.
  @override
  Future<StarterKit?> build() async => null;

  /// Plans a kit for one person. Errors end up in the state.
  Future<void> plan({
    required String hobbyId,
    required SkillLevel level,
    required double budget,
    required String preferences,
    required String language,
  }) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    try {
      final plan = await ref.read(aiRepositoryProvider).planKit(
            hobbyId: hobbyId,
            level: level,
            budget: budget,
            preferences: preferences,
            language: language,
          );
      final listings = await ref.read(listingsRepositoryProvider).getListings(
        hobbyIds: [hobbyId],
        maxPrice: budget,
        limit: 100,
      );
      if (!ref.mounted) return;
      final me = ref.read(currentUserIdProvider);
      state = AsyncData(kitFromPlan(
        plan,
        [
          for (final listing in listings)
            if (listing.sellerId != me) listing,
        ],
        hobbyId: hobbyId,
        budget: budget,
      ));
    } catch (error, stack) {
      if (ref.mounted) state = AsyncError(error, stack);
    }
  }
}

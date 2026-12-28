// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../location/data/models/geo_point.dart';
import '../../../location/data/services/governorate_centers.dart';
import '../../../location/presentation/providers/location_providers.dart';
import '../../data/models/event.dart';
import 'events_provider.dart';
import 'events_repository_provider.dart';

/// Where to look for events, and how far.
class MapArea {
  /// Creates the choice.
  const MapArea({this.center, this.governorateId, this.radiusKm});

  final GeoPoint? center; // null: the whole of Egypt
  final int? governorateId; // null when the center is the phone's position
  final int? radiusKm; // null: any distance

  /// True when the center is where the phone is.
  bool get isMe => center != null && governorateId == null;
}

/// The chosen area of the events map. Starts around your own governorate.
final mapAreaProvider =
    NotifierProvider.autoDispose<MapAreaNotifier, MapArea>(MapAreaNotifier.new);

/// Changes the center and the distance.
class MapAreaNotifier extends Notifier<MapArea> {
  /// Starts with the governorate on the profile, if there is one.
  @override
  MapArea build() => _around(ref.watch(myGovernorateProvider), null);

  // The area around a governorate, or the whole of Egypt.
  MapArea _around(int? id, int? radiusKm) {
    final center = governorateCenters[id];
    if (center == null) return const MapArea();
    return MapArea(
      center: GeoPoint(lat: center[0], lng: center[1]),
      governorateId: id,
      radiusKm: radiusKm,
    );
  }

  /// Looks around a governorate chosen by hand. Null shows all of Egypt.
  void setGovernorate(int? id) => state = _around(id, state.radiusKm);

  /// Looks around the phone. It is asked once; nothing is saved or followed.
  /// Errors are rethrown so the screen can explain them.
  Future<void> useMyPosition() async {
    final me = await ref.read(locationServiceProvider).getPosition();
    if (!ref.mounted) return;
    state = MapArea(center: me, radiusKm: state.radiusKm);
  }

  /// Limits the distance in kilometres. Null means any distance.
  void setRadius(int? km) {
    state = MapArea(
      center: state.center,
      governorateId: state.governorateId,
      radiusKm: km,
    );
  }
}

/// The events for the map: the list's hobby and type, but all of Egypt,
/// because the nearest event may be in the next governorate.
final mapEventsProvider =
    AsyncNotifierProvider.autoDispose<MapEventsNotifier, List<Event>>(
  MapEventsNotifier.new,
  retry: (count, error) => null,
);

/// Loads the events for the map, again whenever the list changes.
class MapEventsNotifier extends AsyncNotifier<List<Event>> {
  /// Uses the list when it already covers all of Egypt.
  @override
  Future<List<Event>> build() async {
    final listed = await ref.watch(eventsProvider.future);
    final list = ref.read(eventsProvider.notifier);
    if (list.governorateId == null) return listed;
    return ref.watch(eventsRepositoryProvider).getUpcoming(
          hobbyIds: list.hobbyId == null ? null : [list.hobbyId!],
          type: list.type,
          limit: 200,
        );
  }
}

/// The events with a pin inside [area], nearest first.
List<Event> eventsInArea(List<Event> events, MapArea area) {
  final center = area.center;
  final pinned = [
    for (final event in events)
      if (event.point != null) event,
  ];
  if (center == null) return pinned;
  final radius = area.radiusKm;
  final near = [
    for (final event in pinned)
      if (radius == null || event.point!.distanceTo(center) <= radius) event,
  ];
  near.sort((a, b) =>
      a.point!.distanceTo(center).compareTo(b.point!.distanceTo(center)));
  return near;
}

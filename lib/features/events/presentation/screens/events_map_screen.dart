// Owner: M2.
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../location/data/models/geo_point.dart';
import '../../../location/presentation/widgets/app_map.dart';
import '../../data/models/event.dart';
import '../providers/events_map_provider.dart';
import '../providers/events_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/map_area_bar.dart';
import 'event_details_screen.dart';

/// Upcoming events as pins on a map, around you or a chosen governorate.
class EventsMapScreen extends ConsumerStatefulWidget {
  /// Creates the map. With [focus] it opens on that event.
  const EventsMapScreen({super.key, this.focus});

  final Event? focus;

  /// Creates the state that remembers the tapped pin.
  @override
  ConsumerState<EventsMapScreen> createState() => _EventsMapScreenState();
}

class _EventsMapScreenState extends ConsumerState<EventsMapScreen> {
  static const _streetZoom = 15.0;

  final _map = MapController();
  bool _mapReady = false;
  late String? _place = widget.focus == null ? null : _placeOf(widget.focus!);

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  // Events at the same address share one pin.
  static String _placeOf(Event event) => '${event.lat},${event.lng}';

  // How close to look for each distance.
  static double _zoomFor(MapArea area) {
    if (area.center == null) return AppMap.egyptZoom;
    return switch (area.radiusKm) { 5 => 12, 10 => 11, 25 => 10, _ => 9 };
  }

  // Shows the events at one pin, or none.
  void _select(String? place) => setState(() => _place = place);

  // Shows the events at a tapped pin, with the pin in view above their card.
  void _selectPin(String place, GeoPoint point) {
    _select(place);
    if (!_mapReady) return;
    final camera = _map.camera;
    _map.move(
      toLatLng(point),
      camera.zoom,
      offset: Offset(0, -camera.nonRotatedSize.height / 4),
    );
  }

  // One card with its distance. It opens the event.
  Widget _buildCard(Event event, MapArea area) {
    final l10n = AppLocalizations.of(context)!;
    final number = intl.NumberFormat('0.#', l10n.localeName);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (area.center != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                l10n.mapKmAway(
                  number.format(event.point!.distanceTo(area.center!)),
                ),
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          EventCard(
            event: event,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => EventDetailsScreen(eventId: event.id),
            )),
          ),
        ],
      ),
    );
  }

  // The map with a pin for every address.
  Widget _buildMap(List<Event> shown, MapArea area) {
    final places = <String, List<Event>>{};
    for (final event in shown) {
      places.putIfAbsent(_placeOf(event), () => []).add(event);
    }
    final colors = Theme.of(context).colorScheme;
    final focus = widget.focus;
    return AppMap(
      controller: _map,
      onReady: () => _mapReady = true,
      center: focus?.point ?? area.center ?? AppMap.egypt,
      zoom: focus == null ? _zoomFor(area) : _streetZoom,
      onTap: (_) => _select(null),
      layers: [
        if (area.center != null && area.radiusKm != null)
          CircleLayer(
            circles: [
              CircleMarker(
                point: toLatLng(area.center!),
                radius: area.radiusKm! * 1000,
                useRadiusInMeter: true,
                color: colors.primary.withValues(alpha: 0.12),
                borderColor: colors.primary,
                borderStrokeWidth: AppSizes.borderWidth,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            if (area.isMe)
              Marker(
                point: toLatLng(area.center!),
                child: Icon(Icons.my_location, color: colors.primary),
              ),
            for (final place in places.entries)
              mapPin(
                context,
                place.value.first.point!,
                label: place.value.map((event) => event.title).join(', '),
                count: place.value.length,
                selected: place.key == _place,
                onTap: () => _selectPin(place.key, place.value.first.point!),
              ),
          ],
        ),
      ],
    );
  }

  // The map; in a wide window the nearest events are listed beside it.
  Widget _buildPage(List<Event> events, MapArea area) {
    final l10n = AppLocalizations.of(context)!;
    final shown = eventsInArea(events, area);
    final focus = widget.focus;
    // An event that already started is not in the list, but was asked for.
    if (focus != null && !shown.any((event) => event.id == focus.id)) {
      shown.add(focus);
    }
    final withoutPin = events.where((event) => event.point == null).length;
    final selected = [
      for (final event in shown)
        if (_placeOf(event) == _place) event,
    ];

    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= AppSizes.twoPanels;
        final map = Stack(
          children: [
            _buildMap(shown, area),
            if (selected.isNotEmpty && !wide)
              Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: box.maxHeight / 2),
                  child: Material(
                    color: Theme.of(context).colorScheme.surface,
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        for (final event in selected) _buildCard(event, area),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
        final notes = [
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Text(l10n.mapNoEvents, textAlign: TextAlign.center),
            ),
          if (withoutPin > 0)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Text(
                l10n.mapWithoutPin(withoutPin),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ];
        if (!wide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [...notes, Expanded(child: map)],
          );
        }
        final listed = selected.isEmpty ? shown : selected;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 3, child: map),
            Expanded(
              flex: 2,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  ...notes,
                  for (final event in listed) _buildCard(event, area),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// Draws the area bar, then the map or its loading, error or empty state.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final events = ref.watch(mapEventsProvider);
    final area = ref.watch(mapAreaProvider);
    // A new center or distance moves the map there.
    ref.listen(mapAreaProvider, (_, next) {
      if (_mapReady) {
        _map.move(toLatLng(next.center ?? AppMap.egypt), _zoomFor(next));
      }
      _select(null);
    });

    Widget body;
    if (events.hasError && !events.isLoading) {
      body = ErrorState(
        onRetry: () {
          ref.invalidate(eventsProvider);
          ref.invalidate(mapEventsProvider);
        },
      );
    } else if (!events.hasValue) {
      body = const LoadingState();
    } else if (events.value!.isEmpty && widget.focus == null) {
      body = EmptyState(
        icon: Icons.event_busy_outlined,
        message: l10n.eventsNone,
      );
    } else {
      body = _buildPage(events.value!, area);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.eventsMap)),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: MapAreaBar(),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

// Owner: M4.
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/geo_point.dart';

/// The point as the map package wants it.
LatLng toLatLng(GeoPoint point) => LatLng(point.lat, point.lng);

/// An OpenStreetMap map with the pins and circles in [layers].
class AppMap extends StatelessWidget {
  /// Creates the map. Without [interactive] it is a still picture.
  const AppMap({
    super.key,
    required this.center,
    required this.zoom,
    this.controller,
    this.layers = const [],
    this.onTap,
    this.onReady,
    this.interactive = true,
  });

  /// The middle of Egypt, for when no place is known.
  static const egypt = GeoPoint(lat: 27.4, lng: 30.9);
  static const egyptZoom = 5.5;

  final GeoPoint center;
  final double zoom;
  final MapController? controller;
  final List<Widget> layers;
  final void Function(GeoPoint point)? onTap;
  final VoidCallback? onReady; // from now on [controller] can move it
  final bool interactive;

  /// Draws the map pictures, the layers and OpenStreetMap's name.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: toLatLng(center),
        initialZoom: zoom,
        onMapReady: onReady,
        minZoom: 4,
        maxZoom: 18,
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        // Turning the map with two fingers confuses more than it helps.
        interactionOptions: InteractionOptions(
          flags: interactive
              ? InteractiveFlag.all & ~InteractiveFlag.rotate
              : InteractiveFlag.none,
        ),
        onTap: onTap == null
            ? null
            : (_, at) => onTap!(GeoPoint(lat: at.latitude, lng: at.longitude)),
      ),
      children: [
        // Tests have no internet, so they show the pins without the pictures.
        if (!useMockData)
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.hobiverse.hobiverse',
            tileBuilder: isDark ? darkModeTileBuilder : null,
          ),
        ...layers,
        Align(
          alignment: AlignmentDirectional.bottomEnd,
          child: ColoredBox(
            color: theme.colorScheme.surface.withValues(alpha: 0.8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Text(
                AppLocalizations.of(context)!.mapCredit,
                style: theme.textTheme.labelSmall,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A pin whose tip stands on [point]. [count] shows how many things are there.
Marker mapPin(
  BuildContext context,
  GeoPoint point, {
  String? label,
  int count = 1,
  bool selected = false,
  VoidCallback? onTap,
}) {
  final colors = Theme.of(context).colorScheme;
  final icon = Badge(
    isLabelVisible: count > 1,
    label: Text('$count'),
    child: Icon(
      Icons.location_on,
      size: selected ? AppSizes.mapPin : AppSizes.mapPin * 0.8,
      color: selected ? colors.error : colors.primary,
    ),
  );
  return Marker(
    point: toLatLng(point),
    width: AppSizes.mapPin,
    height: AppSizes.mapPin,
    alignment: Alignment.topCenter,
    child: Tooltip(
      message: label ?? '',
      child: Semantics(
        button: onTap != null,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Align(alignment: Alignment.bottomCenter, child: icon),
        ),
      ),
    ),
  );
}

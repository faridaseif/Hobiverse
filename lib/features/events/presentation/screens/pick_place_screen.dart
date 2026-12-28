// Owner: M2.
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/page_width.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../location/data/models/geo_point.dart';
import '../../../location/presentation/providers/location_providers.dart';
import '../../../location/presentation/widgets/app_map.dart';
import '../../../location/presentation/widgets/location_error_text.dart';

/// What the map gives back: the pin, and its address when one was found.
class PickedPlace {
  /// Creates the result.
  PickedPlace(this.point, this.address);

  final GeoPoint point;
  final String? address;
}

/// A map to put a pin on. Closes with a [PickedPlace].
class PickPlaceScreen extends ConsumerStatefulWidget {
  /// Opens at [pin], else around [center], else on the whole of Egypt.
  const PickPlaceScreen({super.key, this.pin, this.center});

  final GeoPoint? pin;
  final GeoPoint? center;

  /// Creates the state that holds the pin.
  @override
  ConsumerState<PickPlaceScreen> createState() => _PickPlaceScreenState();
}

class _PickPlaceScreenState extends ConsumerState<PickPlaceScreen> {
  static const _streetZoom = 15.0;
  static const _cityZoom = 11.0;

  final _map = MapController();
  bool _mapReady = false;
  late GeoPoint? _pin = widget.pin;
  bool _locating = false;
  bool _closing = false;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  // Moves the map to where the phone is. The pin stays the user's choice,
  // because the phone's position is only rough.
  Future<void> _goToMe() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _locating = true);
    try {
      final me = await ref.read(locationServiceProvider).getPosition();
      if (mounted && _mapReady) _map.move(toLatLng(me), _streetZoom);
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(locationErrorText(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  // Looks up the address once and closes. Without internet the pin still
  // counts, and the address stays for the user to type.
  Future<void> _finish() async {
    final navigator = Navigator.of(context);
    final language = Localizations.localeOf(context).languageCode;
    setState(() => _closing = true);
    String? address;
    try {
      address =
          await ref.read(addressServiceProvider).addressOf(_pin!, language);
    } catch (_) {
      address = null;
    }
    if (mounted) navigator.pop(PickedPlace(_pin!, address));
  }

  /// Draws the map, the pin and the button.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final zoom = widget.pin != null
        ? _streetZoom
        : (widget.center != null ? _cityZoom : AppMap.egyptZoom);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pickPlaceTitle),
        actions: [
          IconButton(
            tooltip: l10n.useMyLocation,
            onPressed: _locating ? null : _goToMe,
            icon: _locating
                ? const SizedBox.square(
                    dimension: AppSizes.spinner,
                    child: CircularProgressIndicator(
                      strokeWidth: AppSizes.spinnerStroke,
                    ),
                  )
                : const Icon(Icons.my_location),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SafeArea(
        child: PageWidth(
          wide: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: AppMap(
                  controller: _map,
                  onReady: () => _mapReady = true,
                  center: widget.pin ?? widget.center ?? AppMap.egypt,
                  zoom: zoom,
                  onTap: (point) => setState(() => _pin = point),
                  layers: [
                    if (_pin != null)
                      MarkerLayer(
                        markers: [mapPin(context, _pin!, selected: true)],
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    Text(
                      _pin == null ? l10n.pickPlaceHint : l10n.eventPinHelp,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppButton(
                      label: l10n.pickPlaceDone,
                      isLoading: _closing,
                      onPressed: _pin == null ? null : _finish,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

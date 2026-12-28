// Owner: M3. Ready-made ways for other features to open discovery.
//
// For example, M1's "Explore" button on the marketplace banner:
//
//   import '../../../discovery/presentation/screens/discovery_entry.dart';
//   onPressed: () => openStarterKit(context),
import 'package:material_ui/material_ui.dart';

import 'discover_screen.dart';
import 'starter_kit_screen.dart';

/// Opens "Discover a hobby" above the bottom navigation bar.
void openDiscover(BuildContext context) {
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(builder: (_) => const DiscoverScreen()),
  );
}

/// Opens the starter kit builder, with [hobbyId] already picked if given.
void openStarterKit(BuildContext context, {String? hobbyId}) {
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(
      builder: (_) => StarterKitScreen(initialHobbyId: hobbyId),
    ),
  );
}

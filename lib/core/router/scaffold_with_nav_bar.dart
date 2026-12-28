import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../utils/responsive.dart';

/// The five tabs: along the bottom on a phone, and down the side on a tablet,
/// in a wide browser window or on a phone held sideways.
class ScaffoldWithNavBar extends StatelessWidget {
  /// Creates the tabs around the open page.
  const ScaffoldWithNavBar({super.key, required this.shell});

  final StatefulNavigationShell shell;

  // Opens a tab. Tapping the open one goes back to its first page.
  void _open(int index) {
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  // The outlined icon, the filled icon and the name of every tab.
  List<(IconData, IconData, String)> _tabs(AppLocalizations l10n) {
    return [
      (Icons.home_outlined, Icons.home_rounded, l10n.navHome),
      (
        Icons.storefront_outlined,
        Icons.storefront_rounded,
        l10n.navMarketplace
      ),
      (Icons.groups_outlined, Icons.groups_rounded, l10n.navCommunities),
      (Icons.chat_bubble_outline, Icons.chat_bubble_rounded, l10n.navMessages),
      (Icons.person_outline, Icons.person_rounded, l10n.navProfile),
    ];
  }

  // The tabs down the side. They scroll when the window is very low.
  Widget _buildRail(AppLocalizations l10n) {
    return NavigationRail(
      scrollable: true,
      labelType: NavigationRailLabelType.all,
      selectedIndex: shell.currentIndex,
      onDestinationSelected: _open,
      destinations: [
        for (final (icon, selectedIcon, label) in _tabs(l10n))
          NavigationRailDestination(
            icon: Icon(icon),
            selectedIcon: Icon(selectedIcon),
            label: Text(label),
          ),
      ],
    );
  }

  // The tabs along the bottom.
  Widget _buildBar(AppLocalizations l10n) {
    return NavigationBar(
      selectedIndex: shell.currentIndex,
      onDestinationSelected: _open,
      destinations: [
        for (final (icon, selectedIcon, label) in _tabs(l10n))
          NavigationDestination(
            icon: Icon(icon),
            selectedIcon: Icon(selectedIcon),
            label: label,
          ),
      ],
    );
  }

  /// Draws the open page with the tabs beside or below it.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wide = isWideWindow(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      // The page keeps its place in the tree, so turning the phone keeps
      // what was typed and how far it was scrolled.
      body: Row(
        children: [
          if (wide) _buildRail(l10n),
          Expanded(
            key: const ValueKey('page'),
            child: MediaQuery.removePadding(
              context: context,
              // The side tabs already keep clear of a camera cut-out.
              removeLeft: wide && !isRtl,
              removeRight: wide && isRtl,
              child: shell,
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide ? null : _buildBar(l10n),
    );
  }
}

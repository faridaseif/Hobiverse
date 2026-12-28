// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/tap_scale.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/widgets/language_button.dart';
import '../../../checklists/presentation/screens/checklists_screen.dart';
import '../../../community/presentation/screens/community_member_screen.dart';
import '../../../drafts/presentation/screens/drafts_screen.dart';
import '../../../events/presentation/screens/my_events_screen.dart';
import '../../../marketplace/presentation/screens/marketplace_profile_entry.dart';
import '../../../notifications/presentation/screens/notification_settings_screen.dart';

/// Your listings, events, posts, drafts and checklists as tiles, then the language and log out.
class ProfileMenu extends ConsumerWidget {
  /// Creates the menu.
  const ProfileMenu({super.key, required this.onLogOut});

  final VoidCallback onLogOut;

  // One tile: an icon on a club color and a label.
  Widget _tile(
    BuildContext context,
    String colorOf,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    final look = hobbyLook(colorOf);
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: TapScale(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: look.color,
                  foregroundColor: look.ink,
                  child: Icon(icon),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(label, style: Theme.of(context).textTheme.titleSmall),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Two tiles of the same height.
  Widget _pair(Widget first, Widget second) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, const SizedBox(width: AppSpacing.md), second],
        ),
      ),
    );
  }

  /// Draws the eight tiles and the card under them.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final error = Theme.of(context).colorScheme.error;
    return Column(
      children: [
        _pair(
          _tile(context, 'art', Icons.sell_rounded, l10n.myListings,
              () => openMyListings(context)),
          _tile(context, 'lego', Icons.favorite_rounded, l10n.savedTitle,
              () => openSavedListings(context)),
        ),
        _pair(
          _tile(context, 'crochet', Icons.swap_horiz_rounded, l10n.myOffers,
              () => openMyOffers(context)),
          _tile(context, 'music', Icons.shopping_bag_rounded, l10n.myPurchases,
              () => openMyPurchases(context)),
        ),
        _pair(
          _tile(context, 'gaming', Icons.event_rounded, l10n.myEvents,
              () => openMyEvents(context)),
          _tile(context, 'plants', Icons.forum_rounded, l10n.communityMyPage,
              () => openMemberPage(context, ref.read(authProvider) ?? '')),
        ),
        _pair(
          _tile(context, 'photography', Icons.drafts_rounded, l10n.draftsTitle,
              () => openDrafts(context)),
          _tile(context, 'baking', Icons.checklist_rounded,
              l10n.checklistsTitle, () => openChecklists(context)),
        ),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(l10n.language),
                trailing: const LanguageButton(),
              ),
              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: Text(l10n.notifSettingsTitle),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationSettingsScreen(),
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.logout, color: error),
                title: Text(l10n.logOut, style: TextStyle(color: error)),
                onTap: onLogOut,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

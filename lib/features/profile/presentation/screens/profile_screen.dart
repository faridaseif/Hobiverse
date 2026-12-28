// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/language_button.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/theme_toggle_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../community/presentation/screens/community_member_screen.dart';
import '../../../events/presentation/screens/my_events_screen.dart';
import '../../../marketplace/presentation/screens/marketplace_profile_entry.dart';
import '../../data/models/profile.dart';
import '../../../notifications/presentation/widgets/notifications_bell.dart';
import '../providers/profile_providers.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_stats_row.dart';
import 'edit_profile_screen.dart';

/// Your profile: photo and details, stats, your marketplace screens and
/// log out. Pull down to refresh.
class ProfileScreen extends ConsumerWidget {
  /// Creates the screen.
  const ProfileScreen({super.key});

  // Asks first, then signs out. The router then shows the login screen.
  Future<void> _logOut(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.logOutQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.logOut),
          ),
        ],
      ),
    );
    if (sure != true) return;
    try {
      await ref.read(authProvider.notifier).signOut();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
    }
  }

  // Opens the edit screen for this profile.
  void _edit(BuildContext context, Profile profile) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditProfileScreen(profile: profile)),
    );
  }

  // Loads the profile and the stats again.
  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(profileStatsProvider);
    ref.invalidate(myProfileProvider);
    try {
      await ref.read(myProfileProvider.future);
    } catch (_) {
      // The screen shows the error.
    }
  }

  // Your listings, events and posts, the language, then log out.
  Widget _buildMenu(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final error = Theme.of(context).colorScheme.error;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.sell_outlined),
            title: Text(l10n.myListings),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openMyListings(context),
          ),
          ListTile(
            leading: const Icon(Icons.favorite_border),
            title: Text(l10n.savedTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openSavedListings(context),
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: Text(l10n.myOffers),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openMyOffers(context),
          ),
          ListTile(
            leading: const Icon(Icons.shopping_bag_outlined),
            title: Text(l10n.myPurchases),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openMyPurchases(context),
          ),
          ListTile(
            leading: const Icon(Icons.event_outlined),
            title: Text(l10n.myEvents),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openMyEvents(context),
          ),
          ListTile(
            leading: const Icon(Icons.forum_outlined),
            title: Text(l10n.communityMyPage),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openMemberPage(context, ref.read(authProvider) ?? ''),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.language),
            trailing: const LanguageButton(),
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(Icons.logout, color: error),
            title: Text(l10n.logOut, style: TextStyle(color: error)),
            onTap: () => _logOut(context, ref),
          ),
        ],
      ),
    );
  }

  /// Draws the top row, then the profile, or its loading or error state.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final profile = ref.watch(myProfileProvider);
    final loaded = profile.value;

    Widget body;
    if (profile.isLoading && loaded == null) {
      body = const LoadingState();
    } else if (profile.hasError && loaded == null) {
      body = ErrorState(onRetry: () => ref.invalidate(myProfileProvider));
    } else if (loaded == null) {
      body = EmptyState(
        icon: Icons.person_off_outlined,
        message: l10n.profileNotFound,
        actionLabel: l10n.logOut,
        onAction: () => _logOut(context, ref),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            ProfileHeader(profile: loaded),
            const SizedBox(height: AppSpacing.sm),
            ProfileStatsRow(profile: loaded),
            const SizedBox(height: AppSpacing.sm),
            _buildMenu(context, ref),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.profileTitle,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      if (loaded != null)
                        IconButton(
                          tooltip: l10n.editProfile,
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _edit(context, loaded),
                        ),
                      const NotificationsBell(),
                      const ThemeToggleButton(),
                    ],
                  ),
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

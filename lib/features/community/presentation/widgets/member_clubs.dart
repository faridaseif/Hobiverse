// Owner: M2. Memberships come from M3's user_hobbies repository.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/hobby_patch.dart';
import '../../../onboarding/presentation/providers/my_hobbies_provider.dart';
import '../providers/community_session_provider.dart';
import '../screens/community_screen.dart';

/// The ids of the hobbies a member picked.
final memberHobbiesProvider = AsyncNotifierProvider.autoDispose
    .family<MemberHobbiesNotifier, List<String>, String>(
  MemberHobbiesNotifier.new,
  retry: (count, error) => null,
);

/// Loads the hobbies of [userId].
class MemberHobbiesNotifier extends AsyncNotifier<List<String>> {
  /// Riverpod passes the user id here.
  MemberHobbiesNotifier(this.userId);

  final String userId;

  @override
  Future<List<String>> build() async {
    ref.watch(myHobbiesProvider); // you may be looking at your own page
    final all =
        await ref.watch(userHobbiesRepositoryProvider).getMembersByHobby();
    return [
      for (final entry in all.entries)
        if (entry.value.contains(userId)) entry.key,
    ];
  }
}

/// The patches of the clubs a member belongs to. Tapping one opens the club.
class MemberClubs extends ConsumerWidget {
  /// Creates the row for [userId].
  const MemberClubs({super.key, required this.userId});

  final String userId;

  /// Draws the patches; nothing while loading or when there are none.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final mine = ref.watch(memberHobbiesProvider(userId)).value ?? [];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final hobby in ref.watch(communityHobbiesProvider).value ?? [])
            if (mine.contains(hobby.id))
              Tooltip(
                message: isArabic ? hobby.nameAr : hobby.nameEn,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => CommunityScreen(hobbyId: hobby.id),
                  )),
                  child: HobbyPatch(
                    look: hobbyLook(hobby.slug),
                    size: AppSizes.patchSmall,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

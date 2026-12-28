// Owner: M3.
import 'package:intl/intl.dart' as intl;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/post_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/screens/post_details_screen.dart';
import '../../../events/presentation/screens/event_details_screen.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../discovery/data/models/hobby.dart';
import '../../../discovery/presentation/providers/discovery_providers.dart';
import '../../../marketplace/presentation/providers/governorate_options_provider.dart';
import '../../data/models/feed_item.dart';
import '../providers/feed_providers.dart';
import 'event_card.dart';

// The hobby of an item, or null if it is not loaded.
Hobby? _hobbyOf(WidgetRef ref, String hobbyId) {
  for (final hobby in ref.watch(hobbiesProvider).value ?? <Hobby>[]) {
    if (hobby.id == hobbyId) return hobby;
  }
  return null;
}

// Opens a screen above the bottom navigation bar.
void _open(BuildContext context, Widget screen) {
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(builder: (_) => screen),
  );
}

// Likes or unlikes a post, and says so if it fails.
Future<void> _like(BuildContext context, WidgetRef ref, FeedItem post) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = AppLocalizations.of(context)!.somethingWentWrong;
  try {
    await ref.read(feedPostsProvider.notifier).toggleLike(post);
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

// A spinner, an error line or the empty line when there are no items.
Widget? _stateOf(
  AsyncValue<List<FeedItem>> value,
  AppLocalizations l10n,
  String empty,
) {
  final items = value.value ?? [];
  if (items.isNotEmpty) return null;
  if (value.isLoading) return const Center(child: CircularProgressIndicator());
  if (value.hasError) return Text(l10n.somethingWentWrong);
  return Text(empty);
}

/// "Upcoming events": the next workshops and meetups for your hobbies.
class EventsSection extends ConsumerWidget {
  /// Creates the section.
  const EventsSection({super.key});

  /// Draws the header and one card per event.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final events = ref.watch(feedEventsProvider);
    final places = ref.watch(governorateOptionsProvider).value ?? [];
    final state = _stateOf(events, l10n, l10n.feedNoEvents);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.feedUpcomingEvents),
        const SizedBox(height: AppSpacing.sm),
        if (state != null)
          state
        else
          for (final event in events.value!)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: EventCard(
                key: ValueKey(event.id),
                event: event,
                hostName: ref.watch(userNameProvider(event.authorId)),
                onTap: () => _open(
                  context,
                  EventDetailsScreen(eventId: event.id),
                ),
                hobbySlug: _hobbyOf(ref, event.hobbyId)?.slug ?? '',
                placeName: [
                  for (final place in places)
                    if (place.id == event.governorateId)
                      isArabic ? place.nameAr : place.nameEn,
                ].join(),
              ),
            ),
      ],
    );
  }
}

/// "From the community": the newest posts about your hobbies.
class PostsSection extends ConsumerWidget {
  /// Creates the section.
  const PostsSection({super.key});

  /// Draws the header and one PostCard per post.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final posts = ref.watch(feedPostsProvider);
    final date = intl.DateFormat.MMMd(l10n.localeName);
    final state = _stateOf(posts, l10n, l10n.feedNoPosts);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.feedFromCommunity),
        const SizedBox(height: AppSpacing.sm),
        if (state != null)
          state
        else
          for (final post in posts.value!)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: PostCard(
                key: ValueKey(post.id),
                authorName: ref.watch(userNameProvider(post.authorId)),
                isLiked: post.isMine,
                onTap: () => _open(context, PostDetailsScreen(postId: post.id)),
                onLikeTap: () => _like(context, ref, post),
                subtitle: '${_hobbyOf(ref, post.hobbyId)?.name(isArabic) ?? ''}'
                    ' · ${date.format(post.createdAt)}',
                title: post.title.isEmpty ? null : post.title,
                body: post.body,
                imagePath: post.imagePath,
                hobbySlug: _hobbyOf(ref, post.hobbyId)?.slug ?? '',
                likeCount: post.likeCount,
                commentCount: post.commentCount,
              ),
            ),
      ],
    );
  }
}

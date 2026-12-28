import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/config/app_delegates.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/features/auth/presentation/screens/login_screen.dart';
import 'package:hobiverse/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:hobiverse/features/chat/presentation/screens/chat_screen.dart';
import 'package:hobiverse/features/chat/presentation/screens/conversations_screen.dart';
import 'package:hobiverse/features/checklists/presentation/screens/checklists_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/communities_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/community_member_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/community_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/post_details_screen.dart';
import 'package:hobiverse/features/discovery/data/models/hobby.dart';
import 'package:hobiverse/features/discovery/presentation/screens/discover_screen.dart';
import 'package:hobiverse/features/discovery/presentation/screens/hobby_finder_screen.dart';
import 'package:hobiverse/features/discovery/presentation/screens/hobby_guide_screen.dart';
import 'package:hobiverse/features/discovery/presentation/screens/kit_planner_screen.dart';
import 'package:hobiverse/features/discovery/presentation/screens/starter_kit_screen.dart';
import 'package:hobiverse/features/drafts/presentation/screens/drafts_screen.dart';
import 'package:hobiverse/features/events/presentation/screens/create_event_screen.dart';
import 'package:hobiverse/features/events/presentation/screens/event_details_screen.dart';
import 'package:hobiverse/features/events/presentation/screens/events_map_screen.dart';
import 'package:hobiverse/features/events/presentation/screens/events_screen.dart';
import 'package:hobiverse/features/events/presentation/screens/pick_place_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/create_listing_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/marketplace_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/my_listings_screen.dart';
import 'package:hobiverse/features/marketplace/presentation/screens/my_offers_screen.dart';
import 'package:hobiverse/features/notifications/presentation/screens/notification_settings_screen.dart';
import 'package:hobiverse/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:hobiverse/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:hobiverse/features/profile/presentation/screens/profile_screen.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Every main screen fits phones and tablets in both languages, both themes and
/// with large text. An overflow anywhere makes these tests fail.
void main() {
  final screens = <String, Widget>{
    'login': const LoginScreen(),
    'sign up': const SignUpScreen(),
    'onboarding': const OnboardingScreen(),
    'marketplace': const MarketplaceScreen(),
    'create listing': const CreateListingScreen(),
    'my listings': const MyListingsScreen(),
    'my offers': const MyOffersScreen(),
    'communities': const CommunitiesScreen(),
    'community': const CommunityScreen(hobbyId: 'hobby-photography'),
    'member': const CommunityMemberScreen(userId: 'user-salma'),
    'post': const PostDetailsScreen(postId: 'post-1'),
    'events': const EventsScreen(),
    'event': const EventDetailsScreen(eventId: 'event-1'),
    'create event': const CreateEventScreen(),
    'events map': const EventsMapScreen(),
    'pick a place': const PickPlaceScreen(),
    'messages': const ConversationsScreen(),
    'chat': const ChatScreen(
      conversationId: 'chat-1',
      otherUserId: 'user-salma',
      listingId: 'listing-1',
    ),
    'notifications': const NotificationsScreen(),
    'notification settings': const NotificationSettingsScreen(),
    'profile': const ProfileScreen(),
    'drafts': const DraftsScreen(),
    'checklists': const ChecklistsScreen(),
    'discover': const DiscoverScreen(),
    'guide': HobbyGuideScreen(
      hobby: Hobby(
        id: 'hobby-crochet',
        slug: 'crochet',
        nameEn: 'Crochet',
        nameAr: 'الكروشيه',
      ),
    ),
    'starter kit': const StarterKitScreen(),
    'hobby finder': const HobbyFinderScreen(),
    'kit planner': const KitPlannerScreen(),
  };

  // A phone held upright and sideways, and a tablet both ways.
  const windows = {
    'a small phone': Size(320, 2400),
    'a phone held sideways': Size(740, 340),
    'a tablet': Size(800, 1280),
    'a tablet held sideways': Size(1280, 800),
  };

  for (final name in screens.keys) {
    for (final window in windows.keys) {
      testWidgets('$name fits $window', (tester) async {
        tester.view.physicalSize = windows[window]!;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        for (final language in ['en', 'ar']) {
          for (final scale in [1.0, 1.5]) {
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            await tester.pumpWidget(ProviderScope(
              key: UniqueKey(),
              child: MaterialApp(
                // Light with normal text, dark with large text.
                theme: scale == 1 ? AppTheme.light : AppTheme.dark,
                locale: Locale(language),
                localizationsDelegates: appDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: screens[name],
              ),
            ));
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: '$name overflows on $window in $language at $scale',
            );
          }
        }
      });
    }
  }
}

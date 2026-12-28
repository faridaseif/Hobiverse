// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_preferences.dart';
import '../../../marketplace/presentation/providers/current_user_provider.dart';
import '../providers/my_hobbies_provider.dart';
import '../screens/onboarding_screen.dart';

/// Opens "What do you love?" over the feed the first time someone without any
/// hobbies signs in on this device. Skipping it is fine: it won't come back.
class OnboardingGate extends ConsumerStatefulWidget {
  /// Creates the gate around the feed.
  const OnboardingGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends ConsumerState<OnboardingGate> {
  String? _checkedUser;

  // Opens the picker once per user, after the hobbies have loaded.
  void _check(String userId, AsyncValue<List<String>> hobbies) {
    if (userId.isEmpty || userId == _checkedUser) return;
    if (!hobbies.hasValue || hobbies.isLoading) return;
    _checkedUser = userId;
    if (hobbies.value!.isNotEmpty) return;
    final preferences = ref.read(preferencesProvider);
    final key = 'onboarding_seen_$userId';
    if (preferences?.getBool(key) ?? false) return;
    preferences?.setBool(key, true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    });
  }

  /// Draws the feed as it is.
  @override
  Widget build(BuildContext context) {
    _check(ref.watch(currentUserIdProvider), ref.watch(myHobbiesProvider));
    return widget.child;
  }
}

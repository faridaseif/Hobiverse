import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/features/community/presentation/providers/communities_provider.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/features/auth/presentation/providers/auth_provider.dart';

void main() {
  test('joining survives switching test users', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var list = await container.read(communitiesProvider.future);
    final lego = list.firstWhere((c) => c.slug == 'lego');
    expect(lego.isJoined, isFalse);
    await container.read(communitiesProvider.notifier).toggleJoin(lego);

    // Switch to Omar: he is not a member, but the member count stays.
    container.read(authProvider.notifier).testAs(mockOmar);
    list = await container.read(communitiesProvider.future);
    final legoForOmar = list.firstWhere((c) => c.slug == 'lego');
    expect(legoForOmar.isJoined, isFalse);
    expect(legoForOmar.memberCount, lego.memberCount + 1);

    // Back to Farida: still joined.
    container.read(authProvider.notifier).testAs(mockFarida);
    list = await container.read(communitiesProvider.future);
    expect(list.firstWhere((c) => c.slug == 'lego').isJoined, isTrue);
  });

  test('search filters the list', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(communitiesProvider.future);
    await container.read(communitiesProvider.notifier).search('bak');
    final list = await container.read(communitiesProvider.future);
    expect(list.single.slug, 'baking');
  });
}

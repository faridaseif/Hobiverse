// Asks the real "ai" function, so it uses up some of the day's free requests:
//
//   flutter test --no-pub test_live_ai
//
// It signs in as tester1 with the password in .env.seed, prints the answers
// for a person to judge the Egyptian Arabic, and deletes the post it makes.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/config/app_delegates.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/core/database/local_database.dart';
import 'package:hobiverse/core/supabase/supabase_provider.dart';
import 'package:hobiverse/features/ai/data/models/ai_exception.dart';
import 'package:hobiverse/features/ai/data/models/hobby_answers.dart';
import 'package:hobiverse/features/ai/data/models/translated_text.dart';
import 'package:hobiverse/features/ai/data/repositories/ai_repository.dart';
import 'package:hobiverse/features/ai/data/repositories/supabase_ai_repository.dart';
import 'package:hobiverse/features/ai/presentation/providers/ai_providers.dart';
import 'package:hobiverse/features/checklists/data/models/checklist_item.dart';
import 'package:hobiverse/features/checklists/data/repositories/local_checklists_repository.dart';
import 'package:hobiverse/features/checklists/presentation/providers/checklists_provider.dart';
import 'package:hobiverse/features/discovery/presentation/providers/kit_planner_provider.dart';
import 'package:hobiverse/features/discovery/presentation/widgets/save_kit_button.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../tool/seed/seed_api.dart' show readEnv;

void main() {
  final env = {...readEnv('.env'), ...readEnv('.env.seed')};
  final arabic = RegExp(r'[\u0600-\u06FF]');
  // Everyday Egyptian words, and formal ones that should not appear.
  final egyptian =
      RegExp('عايز|عاوز|مش|إزاي|ازاي|دلوقتي|ده|دي|علشان|عشان|اللي|بتا');
  final formal = RegExp(r'(^|\s)(يريد|أريد|كيف|ليس|الآن|هذا|هذه|لماذا)(\s|$)');
  late SupabaseClient db;
  late AiRepository ai;
  late List<Map<String, dynamic>> hobbies;

  SupabaseClient client() => SupabaseClient(
        env['SUPABASE_URL']!,
        env['SUPABASE_PUBLISHABLE_KEY']!,
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
          autoRefreshToken: false,
        ),
      );
  // Lets a new free minute begin.
  Future<void> pause() => Future<void>.delayed(const Duration(seconds: 25));

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = null; // real internet, also in widget tests
    sqfliteFfiInit();
    db = client();
    await db.auth.signInWithPassword(
        email: 'tester1@hobiverse.test', password: env['SEED_USER_PASSWORD']!);
    ai = SupabaseAiRepository(db);
    hobbies = await db.from('hobbies').select('id, slug');
  });
  tearDownAll(() => db.dispose());

  test('signed-out people are refused', () async {
    final visitor = client();
    addTearDown(visitor.dispose);
    await expectLater(
      SupabaseAiRepository(visitor).translate(
          TranslatedContent.post, '00000000-0000-4000-8000-000000000000', 'ar'),
      throwsA(isA<AiException>()),
    );
  });

  test('translates both ways, from the cache, and again after an edit',
      () async {
    final hobby = await db.from('hobbies').select('id').eq('slug', 'crochet');
    final post = await db
        .from('posts')
        .insert({
          'author_id': db.auth.currentUser!.id,
          'hobby_id': hobby.first['id'],
          'type': PostType.question.name,
          'title': 'How do I fix this?',
          'body': "I don't want to throw this yarn away 😅\n"
              "It's 150 EGP and I need it now. Thanks @salma!",
        })
        .select('id')
        .single();
    final id = post['id'] as String;
    addTearDown(() => db.from('posts').delete().eq('id', id));

    final ar = await ai.translate(TranslatedContent.post, id, 'ar');
    printOnFailure(ar.body);
    // ignore: avoid_print
    print('AR title: ${ar.title}\nAR body: ${ar.body}');
    expect(ar.body, matches(egyptian));
    expect(ar.body, isNot(matches(formal)));
    for (final kept in ['😅', '@salma', '\n']) {
      expect(ar.body, contains(kept));
    }
    expect(ar.body, matches(RegExp('150|١٥٠')));

    final again = await ai.translate(TranslatedContent.post, id, 'ar');
    expect(again.body, ar.body, reason: 'saved, so word for word the same');

    await db.from('posts').update({
      'title': 'عايزة أبدأ كروشيه',
      'body': 'مش عارفة أجيب خيط كويس منين، حد يساعدني؟',
    }).eq('id', id);
    final en = await ai.translate(TranslatedContent.post, id, 'en');
    // ignore: avoid_print
    print('EN title: ${en.title}\nEN body: ${en.body}');
    expect('${en.title}${en.body}', isNot(matches(arabic)));
    expect(en.body.toLowerCase(), matches('yarn|thread')); // خيط is both
  }, timeout: const Timeout(Duration(minutes: 3)));

  for (final language in ['ar', 'en']) {
    test('finds hobbies in $language', () async {
      await pause();
      final matches = await ai.findHobbies(
        HobbyAnswers(
          interests: ['Calm', 'Making things by hand'],
          level: SkillLevel.beginner,
          budget: 600,
          hours: 3,
          preferences: 'At home, not noisy',
        ),
        language,
      );
      final slugs = {for (final h in hobbies) h['id']: h['slug']};
      for (final match in matches) {
        // ignore: avoid_print
        print('${slugs[match.hobbyId]}: ${match.why} | ${match.firstStep}');
        expect(slugs, contains(match.hobbyId));
        expect(arabic.hasMatch(match.why), language == 'ar');
      }
      expect(matches.length, 3);
    }, timeout: const Timeout(Duration(minutes: 2)));
  }

  // The way the planner screen does it: plan, match, save, edit.
  for (final (language, slug, budget) in [
    ('ar', 'crochet', 600.0),
    ('en', 'photography', 15000.0),
  ]) {
    testWidgets('a real $slug kit in $language becomes a checklist',
        (tester) async {
      final hobby = hobbies.firstWhere((h) => h['slug'] == slug)['id'];
      final file = LocalDatabase(
          factory: databaseFactoryFfiNoIsolate, path: inMemoryDatabasePath);
      final lists = LocalChecklistsRepository(file, 'tester');
      final app = ProviderContainer(overrides: [
        supabaseProvider.overrideWithValue(db),
        aiRepositoryProvider.overrideWithValue(ai),
        checklistsRepositoryProvider.overrideWithValue(lists),
      ]);
      app.listen(kitPlannerProvider, (_, __) {});

      late final List<Map<String, dynamic>> active;
      await tester.runAsync(() async {
        await pause();
        await app.read(kitPlannerProvider.notifier).plan(
              hobbyId: hobby as String,
              level: SkillLevel.beginner,
              budget: budget,
              preferences: '',
              language: language,
            );
        active = await db
            .from('listings')
            .select('id, title, price')
            .eq('hobby_id', hobby)
            .eq('status', 'active');
        await app.read(checklistsProvider.future);
      });
      final kit = app.read(kitPlannerProvider).requireValue!;
      // ignore: avoid_print
      print('Advice: ${kit.advice}\nEssentials ~${kit.essentialEstimate} EGP '
          'of ${kit.budget}; listings: $active');
      for (final line in kit.lines) {
        final item = line.item;
        // ignore: avoid_print
        print('${item.nameEn} / ${item.nameAr} ~${item.estPrice} '
            '${item.essential ? 'ESSENTIAL ' : ''}| ${item.note} | '
            '${line.listing?.title ?? '-'} ${line.listing?.price ?? ''}');
        expect(arabic.hasMatch(item.nameAr), isTrue);
        expect(arabic.hasMatch(item.nameEn), isFalse);
        expect(item.nameEn,
            isNot(matches(RegExp('canon|nikon|sony', caseSensitive: false))));
        expect(item.estPrice, greaterThan(0));
        expect('${item.note} ${kit.advice}', isNot(matches(RegExp(r'\bL\d'))));
        if (line.listing == null) continue;
        final real = active.firstWhere((row) => row['id'] == line.listing!.id);
        expect(line.listing!.price, (real['price'] as num).toDouble());
      }
      expect(kit.total, lessThanOrEqualTo(budget));
      expect(arabic.hasMatch(kit.advice), language == 'ar');

      await tester.pumpWidget(UncontrolledProviderScope(
        container: app,
        child: MaterialApp(
          locale: Locale(language),
          localizationsDelegates: appDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SaveKitButton(kit: kit, title: 'My $slug kit')),
        ),
      ));
      await tester.pump();
      await tester.runAsync(() async {
        await tester.tap(find.byType(SaveKitButton));
        await Future<void>.delayed(const Duration(seconds: 1));
      });
      final saved = (await tester.runAsync(lists.getChecklists))!.single;
      expect(saved.title, 'My $slug kit');
      expect(saved.items.length, kit.lines.length);
      expect(saved.items.map((item) => item.listingId).nonNulls.toSet(),
          kit.found.map((line) => line.listing!.id).toSet());

      // Tick one, add one, delete one: read back from SQLite.
      await tester.runAsync(() async {
        final notifier = app.read(checklistsProvider.notifier);
        await notifier.saveItem(saved.id!, saved.items.first.withDone(true));
        await notifier.saveItem(saved.id!, ChecklistItem(name: 'Mine'));
        await notifier.deleteItem(saved.id!, saved.items.last.id!);
      });
      final edited = (await tester.runAsync(lists.getChecklists))!.single;
      expect(edited.items.first.done, isTrue);
      expect(edited.items.last.name, 'Mine');
      expect(edited.items.length, saved.items.length);

      await tester.pumpWidget(const SizedBox());
      app.dispose();
      await tester.runAsync(file.close);
    }, timeout: const Timeout(Duration(minutes: 2)));
  }
}

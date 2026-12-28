// Asks the real "ai" function, so it uses up some of the day's free requests:
//
//   flutter test --no-pub test_live_ai
//
// It signs in as tester1 with the password in .env.seed, prints the answers
// for a person to judge the Egyptian Arabic, and deletes the post it makes.
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/features/ai/data/models/ai_exception.dart';
import 'package:hobiverse/features/ai/data/models/hobby_answers.dart';
import 'package:hobiverse/features/ai/data/models/translated_text.dart';
import 'package:hobiverse/features/ai/data/repositories/ai_repository.dart';
import 'package:hobiverse/features/ai/data/repositories/supabase_ai_repository.dart';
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
    db = client();
    await db.auth.signInWithPassword(
        email: 'tester1@hobiverse.test', password: env['SEED_USER_PASSWORD']!);
    ai = SupabaseAiRepository(db);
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
    expect(en.body.toLowerCase(), contains('yarn'));
  }, timeout: const Timeout(Duration(minutes: 3)));

  for (final language in ['ar', 'en']) {
    test('finds hobbies and plans a kit in $language', () async {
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
      final hobbies = await db.from('hobbies').select('id, slug');
      final slugs = {for (final h in hobbies) h['id']: h['slug']};
      for (final match in matches) {
        // ignore: avoid_print
        print('${slugs[match.hobbyId]}: ${match.why} | ${match.firstStep}');
        expect(slugs, contains(match.hobbyId));
        expect(arabic.hasMatch(match.why), language == 'ar');
      }
      expect(matches.length, 3);

      await pause();
      final crochet = hobbies.firstWhere((h) => h['slug'] == 'crochet')['id'];
      final kit = await ai.planKit(
        hobbyId: crochet as String,
        level: SkillLevel.beginner,
        budget: 600,
        language: language,
      );
      // ignore: avoid_print
      print('Advice: ${kit.advice}');
      final active = await db
          .from('listings')
          .select('id')
          .eq('hobby_id', crochet)
          .eq('status', 'active');
      final real = [for (final row in active) row['id']];
      for (final planned in kit.items) {
        final item = planned.item;
        // ignore: avoid_print
        print('${item.nameEn} / ${item.nameAr} ~${item.estPrice} EGP '
            '${item.essential ? '(essential)' : ''} ${item.note} '
            '${planned.listingIds.length} listing(s)');
        expect(real, containsAll(planned.listingIds));
      }
      expect(kit.items.length, inInclusiveRange(3, 12));
      expect(arabic.hasMatch(kit.advice), language == 'ar');
    }, timeout: const Timeout(Duration(minutes: 4)));
  }
}

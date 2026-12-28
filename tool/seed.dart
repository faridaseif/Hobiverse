// Adds the sample data to the Supabase project in .env:
//
//   dart tool/seed.dart            shows what is missing and changes nothing
//   dart tool/seed.dart --apply    adds it
//
// Safe to repeat: rows have fixed ids and only missing ones are added. Existing
// rows are never edited or deleted, and once the seed has finished it does
// nothing more, so samples you delete in the app stay deleted.
import 'dart:io';

import 'package:hobiverse/features/profile/data/models/profile.dart';

import 'seed/seed_api.dart';
import 'seed/seed_rows.dart';

const _domain = 'hobiverse.test';

/// Shows or adds the sample data.
Future<void> main(List<String> args) async {
  var folder = '.';
  for (final arg in args) {
    if (arg.startsWith('--env-dir=')) folder = arg.substring(10); // rehearsals
  }
  final env = {...readEnv('$folder/.env'), ...readEnv('$folder/.env.seed')};
  final api = SeedApi(env['SUPABASE_URL']!.replaceAll(RegExp(r'/+$'), ''),
      env['SUPABASE_SECRET_KEY']!);
  try {
    await _seed(api, env['SEED_USER_PASSWORD'] ?? '', args.contains('--apply'));
  } finally {
    api.close();
  }
}

Future<void> _seed(SeedApi api, String password, bool apply) async {
  final accounts = {for (final a in await api.accounts()) a['email']: a};
  final profiles = await SeedRows.profiles();
  final first = accounts['${profiles.first.username}@$_domain'];
  if ((first?['app_metadata'] as Map?)?['hobiverse_seeded'] == true) {
    stdout.writeln('The sample data was already added. Nothing to do.');
    return;
  }

  // Hobbies and governorates must already be there.
  final hobbies = {
    for (final h in await api.read('hobbies', 'id,slug'))
      'hobby-${h['slug']}': h['id'] as String,
  };
  final places = {
    for (final g in await api.read('governorates', 'id,name_en'))
      g['name_en'] as String: g['id'] as int,
  };
  if (hobbies.length < 10 || places.length < 27) {
    throw Exception('Run supabase/seed.sql first: hobbies or governorates are '
        'missing');
  }

  final users = <String, String>{};
  for (final p in profiles) {
    final email = '${p.username}@$_domain';
    final existing = accounts[email];
    if (existing != null) {
      users[p.id] = existing['id'] as String;
    } else if (apply) {
      if (password.length < 8) throw Exception('Set SEED_USER_PASSWORD');
      users[p.id] = await api.createAccount(
          email, password, {'username': p.username, 'full_name': p.fullName});
    } else {
      users[p.id] = seedId(p.id); // a stand-in, only for the preview
    }
    stdout.writeln('${existing == null ? '+' : '='} account $email');
  }
  final rows = SeedRows(users, hobbies, places);
  if (apply) await _fillProfiles(api, rows, profiles);

  // Parents before children. Each table's key finds the rows already there.
  Future<void> add(String table, String key, List<Row> wanted) =>
      _addMissing(api, table, key, wanted, apply);
  await add('user_hobbies', 'user_id,hobby_id', await rows.memberships());
  await add('listings', 'id', rows.listings());
  final listingImages = rows.listingImages();
  final postImages = rows.postImages();
  final events = rows.events(); // now rows.photos is complete
  if (apply) {
    for (final photo in rows.photos) {
      await api.upload(photo.bucket, photo.path, photo.file);
    }
  }
  stdout.writeln('+ ${rows.photos.length} photos in storage');
  await add('listing_images', 'id', listingImages);
  await add('offers', 'id', rows.offers());
  if (apply) {
    for (final deal in rows.deals()) {
      // The same steps as in the app: accept, then complete.
      await api.change('offers', 'id=eq.${deal[0]}&status=eq.pending',
          {'status': 'accepted'});
      await api.change('listings', 'id=eq.${deal[1]}&status=eq.reserved',
          {'status': 'sold'});
    }
  }
  await add('reviews', 'id', rows.reviews());
  await add('posts', 'id', rows.posts());
  await add('post_images', 'id', postImages);
  await add('comments', 'id', rows.comments(replies: false));
  await add('comments', 'id', rows.comments(replies: true));
  await add('post_likes', 'post_id,user_id', rows.likes());
  await add('follows', 'follower_id,followee_id', rows.follows());
  await add('events', 'id', events);
  await add('event_rsvps', 'event_id,user_id', rows.rsvps());
  final chats = await rows.chats();
  await add('conversations', 'id', chats[0]);
  await add('conversation_members', 'conversation_id,user_id', chats[1]);
  await add('messages', 'id', chats[2]);

  if (!apply) {
    stdout.writeln('\nPreview only. Add --apply to write this.');
    return;
  }
  await api.markSeeded(users[profiles.first.id]!);
  stdout.writeln('\nDone.');
}

// Fills in the bio and place of new sample profiles, never of edited ones.
Future<void> _fillProfiles(
    SeedApi api, SeedRows rows, List<Profile> profiles) async {
  for (final p in profiles) {
    await api.change(
      'profiles',
      'id=eq.${rows.users[p.id]}&bio=is.null&governorate_id=is.null',
      {'bio': p.bio, 'governorate_id': rows.place(p.governorateId)},
    );
  }
}

// Inserts the rows whose key columns are not in the table yet.
Future<void> _addMissing(
    SeedApi api, String table, String key, List<Row> wanted, bool apply) async {
  final columns = key.split(',');
  String keyOf(Row row) => [for (final c in columns) row[c]].join('/');
  final existing = {
    for (final row in await api.read(table, key)) keyOf(row),
  };
  final missing = [
    for (final row in wanted)
      if (!existing.contains(keyOf(row))) row,
  ];
  if (apply && missing.isNotEmpty) await api.insert(table, missing);
  stdout.writeln('+ ${missing.length} $table '
      '(${wanted.length - missing.length} of the samples already there, '
      '${existing.length} rows in the table)');
}

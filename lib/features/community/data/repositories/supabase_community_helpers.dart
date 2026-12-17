// Owner: M2. Small helpers shared by the M2 Supabase repositories.
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/storage_buckets.dart';
import '../models/community_exception.dart';

/// The signed-in user's id, or CommunityError.notSignedIn.
String signedInUserId(SupabaseClient client) {
  final user = client.auth.currentUser;
  if (user == null) throw CommunityException(CommunityError.notSignedIn);
  return user.id;
}

/// Turns a database error into a CommunityException the screens understand.
/// Network and other errors are passed on unchanged ("Something went wrong").
Object communityError(Object error) {
  if (error is! PostgrestException) return error;
  switch (error.code) {
    case '42501': // row level security, or "only the post author"
      return CommunityException(CommunityError.notOwner);
    case '23514': // a check constraint, e.g. empty or too long text
      return CommunityException(CommunityError.invalidText);
    case '23503': // the post or comment no longer exists
      return CommunityException(CommunityError.notFound);
    case '23505': // a unique key, e.g. the same report twice
      return CommunityException(CommunityError.alreadyReported);
    case 'P0001': // a message raised by our own triggers
      if (error.message.contains('Replies')) {
        return CommunityException(CommunityError.invalidReply);
      }
      if (error.message.contains('question')) {
        return CommunityException(CommunityError.notQuestion);
      }
  }
  return error;
}

/// True for "already exists", which a like or follow can safely ignore.
bool isDuplicate(Object error) =>
    error is PostgrestException && error.code == '23505';

/// Removes the characters that have a meaning in a PostgREST filter, so
/// typed text can be used inside an ilike pattern.
String cleanSearch(String? text) {
  return (text ?? '').replaceAll(RegExp(r'[,()%*\\]'), ' ').trim();
}

/// Uploads a local photo to the post-images bucket under
/// {userId}/{folder}/ and returns its object path.
Future<String> uploadPostImage(
  SupabaseClient client,
  String userId,
  String folder,
  String filePath,
) async {
  final extension = filePath.split('.').last.toLowerCase();
  final name = '${DateTime.now().microsecondsSinceEpoch}.$extension';
  final path = '$userId/$folder/$name';
  await client.storage
      .from(StorageBuckets.postImages)
      .upload(path, File(filePath));
  return path;
}

/// Deletes photos from storage. A leftover file is harmless, so errors
/// are ignored.
Future<void> removePostImages(SupabaseClient client, List<String> paths) async {
  if (paths.isEmpty) return;
  try {
    await client.storage.from(StorageBuckets.postImages).remove(paths);
  } catch (_) {}
}

/// The number from an embedded count, e.g. post_likes: [{count: 3}].
int embeddedCount(Object? value) {
  if (value is List && value.isNotEmpty) {
    return (value.first as Map<String, dynamic>)['count'] as int? ?? 0;
  }
  return 0;
}

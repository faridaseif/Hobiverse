// Owner: M2. DEV ONLY: replaced by Supabase in Phase 7.
import '../models/comment.dart';
import '../models/follow.dart';
import '../models/post.dart';
import 'mock_community_data.dart';

/// The fake community data, kept in memory and shared by the mock
/// repositories, so changes survive navigation and switching test users.
class MockCommunityStore {
  final List<Post> posts = mockPosts();
  final List<Comment> comments = mockComments();
  final Map<String, List<String>> likes = mockLikes();
  final Map<String, List<String>> members = mockMembers();
  final List<Follow> follows = mockFollows();
  int _nextId = 100;

  /// A new unique id such as "post-100".
  String newId(String prefix) {
    _nextId++;
    return '$prefix-$_nextId';
  }
}

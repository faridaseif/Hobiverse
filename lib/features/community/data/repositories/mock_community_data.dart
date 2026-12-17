// Owner: M2. Sample data for the mock community repositories.
import '../../../../core/constants/enums.dart';
// DEV ONLY: the fake users and hobbies are shared with M1's mock data.
import '../../../marketplace/data/repositories/mock_marketplace_data.dart';
import '../models/comment.dart';
import '../models/follow.dart';
import '../models/post.dart';
import '../models/post_image.dart';

// Hobby ids are "hobby-" + the slug in supabase/seed.sql (same as M1's mock).
const _art = 'hobby-art';
const _baking = 'hobby-baking';
const _crafts = 'hobby-crafts';
const _crochet = 'hobby-crochet';
const _gaming = 'hobby-gaming';
const _lego = 'hobby-lego';
const _music = 'hobby-music';
const _photography = 'hobby-photography';
const _plants = 'hobby-plants';
const _sports = 'hobby-sports';

// Builds one post. A higher number means a newer post.
Post _post(int number, String author, String hobby, PostType type, String body,
    {String? title, String? photo}) {
  final id = 'post-$number';
  return Post(
    id: id,
    authorId: author,
    hobbyId: hobby,
    type: type,
    title: title,
    body: body,
    createdAt: DateTime(2026, 12, number, 18),
    images: [
      if (photo != null)
        PostImage(
          id: '$id-image',
          postId: id,
          path: 'assets/images/hobbies/$photo',
          position: 0,
        ),
    ],
  );
}

/// The sample posts: discussions (including recommendations), Q&A and showcases.
List<Post> mockPosts() {
  return [
    _post(
        1,
        mockSalma,
        _crochet,
        PostType.showcase,
        'Three weeks of evenings and it is finally done! Cotton yarn from '
        'Wekalet El Balah, a 4 mm hook and a lot of patience.',
        title: 'My finished crochet bag',
        photo: 'crochet.jpg'),
    _post(
        2,
        mockOmar,
        _photography,
        PostType.question,
        'I shoot street photos in Downtown Cairo. Which lens should I get '
        'first for my Canon if my budget is about 8,000 EGP?',
        title: 'Best beginner lens under 8,000 EGP?'),
    _post(
        3,
        mockNour,
        _plants,
        PostType.discussion,
        'Recommendation: the nurseries on Mansoureya Road in Giza have '
        'healthy pothos and snake plants for half the mall prices.',
        title: 'Where to buy cheap plants in Giza'),
    _post(
        4,
        mockYoussef,
        _gaming,
        PostType.discussion,
        'Anyone up for a weekly FIFA night in Nasr City? '
        'Thinking Thursdays after 8 pm.'),
    _post(
        5,
        mockMariam,
        _baking,
        PostType.showcase,
        'My first sourdough after a month of feeding the starter. '
        'The Alexandria humidity made it rise so fast!',
        title: 'First sourdough loaf',
        photo: 'baking.jpg'),
    _post(
        6,
        mockFarida,
        _art,
        PostType.question,
        'I want to start painting landscapes. Should a beginner buy '
        'acrylics or gouache?',
        title: 'Acrylic or gouache for beginners?'),
    _post(
        7,
        mockOmar,
        _sports,
        PostType.discussion,
        'Recommendation: the padel courts in New Cairo are cheapest '
        'before 4 pm on weekdays. Bring your own balls.',
        title: 'Cheap padel courts in New Cairo'),
    _post(8, mockSalma, _lego, PostType.showcase,
        'Built this one with my little brother over the weekend.',
        title: 'Weekend LEGO build', photo: 'lego.jpg'),
    _post(9, mockNour, _music, PostType.question,
        'Does anyone know a patient oud teacher in Alexandria?',
        title: 'Oud teacher in Alexandria?'),
    _post(10, mockYoussef, _crafts, PostType.discussion,
        'Tip: sand resin coasters with wet 1000-grit paper for a glass finish.'),
  ];
}

// Builds one comment. A higher number means a newer comment.
Comment _comment(int number, String post, String author, String body,
    {String? parent, bool best = false}) {
  return Comment(
    id: 'comment-$number',
    postId: post,
    authorId: author,
    parentId: parent,
    body: body,
    isBestAnswer: best,
    createdAt: DateTime(2026, 12, 11, 9, number),
  );
}

/// The sample comments and replies.
List<Comment> mockComments() {
  return [
    _comment(
        1, 'post-1', mockNour, 'Gorgeous colors! How much yarn did it take?'),
    _comment(2, 'post-1', mockSalma, 'Four balls of 100 g each.',
        parent: 'comment-1'),
    _comment(
        3, 'post-2', mockFarida, 'A used 50 mm f/1.8 is perfect for street.'),
    _comment(4, 'post-2', mockOmar, 'Thanks! Is autofocus fast enough?',
        parent: 'comment-3'),
    _comment(5, 'post-2', mockMariam,
        'Get the 50 mm f/1.8 STM. It is about 6,500 EGP and very sharp.',
        best: true),
    _comment(6, 'post-6', mockSalma,
        'Acrylics. They dry fast and forgive mistakes.'),
    _comment(7, 'post-4', mockOmar, 'Count me in!'),
  ];
}

/// Who liked each post (post id to user ids).
Map<String, List<String>> mockLikes() {
  return {
    'post-1': [mockFarida, mockNour, mockMariam],
    'post-2': [mockSalma],
    'post-3': [mockFarida, mockOmar],
    'post-5': [mockSalma, mockYoussef],
    'post-8': [mockFarida],
  };
}

/// The members of each community (hobby id to user ids).
Map<String, List<String>> mockMembers() {
  return {
    _art: [mockFarida, mockSalma],
    _baking: [mockMariam, mockNour],
    _crafts: [mockYoussef, mockSalma],
    _crochet: [mockSalma, mockFarida, mockNour],
    _gaming: [mockYoussef, mockOmar],
    _lego: [mockSalma],
    _music: [mockNour],
    _photography: [mockOmar, mockFarida, mockMariam],
    _plants: [mockNour, mockFarida],
    _sports: [mockOmar],
  };
}

/// The sample follows.
List<Follow> mockFollows() {
  Follow follow(String from, String to, int day) => Follow(
      followerId: from, followeeId: to, createdAt: DateTime(2026, 12, day));
  return [
    follow(mockFarida, mockSalma, 1),
    follow(mockFarida, mockOmar, 2),
    follow(mockSalma, mockFarida, 3),
    follow(mockNour, mockFarida, 4),
    follow(mockOmar, mockSalma, 5),
    follow(mockMariam, mockSalma, 6),
  ];
}

// Owner: M2.
/// What can be translated.
enum TranslatedContent { post, comment, listing, event }

/// The translation of a title and a text. The original is never changed.
class TranslatedText {
  /// Creates the translation.
  TranslatedText({required this.title, required this.body});

  final String title; // empty when the original has no title
  final String body;

  /// Builds the translation from the Edge Function's answer.
  factory TranslatedText.fromMap(Map<String, dynamic> map) {
    return TranslatedText(
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
    );
  }

  /// Turns the translation into a map.
  Map<String, dynamic> toMap() => {'title': title, 'body': body};
}

// Owner: M1.
/// Someone a listing could have gone to.
class DealPerson {
  /// Creates a person.
  DealPerson({
    required this.id,
    required this.name,
    required this.avatarUrl,
  });

  final String id;
  final String name;
  final String? avatarUrl; // null shows the first letter of the name

  /// Builds a person from a row of listing_buyer_candidates().
  factory DealPerson.fromMap(Map<String, dynamic> map) {
    final fullName = map['full_name'] as String? ?? '';
    return DealPerson(
      id: map['id'] as String,
      name: fullName.isEmpty ? map['username'] as String : fullName,
      avatarUrl: map['avatar_url'] as String?,
    );
  }

  /// Turns the person back into the same kind of row.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': name,
      'full_name': name,
      'avatar_url': avatarUrl,
    };
  }
}

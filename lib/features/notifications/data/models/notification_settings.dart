// Owner: M4.
/// Which push notifications someone wants (a row of notification_settings).
/// The list inside the app always shows everything.
class NotificationSettings {
  /// Creates the settings. Everything is on until it is turned off.
  const NotificationSettings({
    this.messages = true,
    this.offers = true,
    this.community = true,
    this.events = true,
  });

  final bool messages;
  final bool offers; // offers and reviews
  final bool community; // comments, likes and follows
  final bool events; // RSVPs and reminders

  /// Builds the settings from a database row.
  factory NotificationSettings.fromMap(Map<String, dynamic> map) {
    return NotificationSettings(
      messages: map['messages'] as bool,
      offers: map['offers'] as bool,
      community: map['community'] as bool,
      events: map['events'] as bool,
    );
  }

  /// Turns the settings into the columns of a row.
  Map<String, dynamic> toMap() {
    return {
      'messages': messages,
      'offers': offers,
      'community': community,
      'events': events,
    };
  }

  /// A copy with some switches changed.
  NotificationSettings copyWith({
    bool? messages,
    bool? offers,
    bool? community,
    bool? events,
  }) {
    return NotificationSettings(
      messages: messages ?? this.messages,
      offers: offers ?? this.offers,
      community: community ?? this.community,
      events: events ?? this.events,
    );
  }
}

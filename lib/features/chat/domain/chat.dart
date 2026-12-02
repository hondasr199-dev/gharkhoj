/// Chat domain (wireframes S22–S23, spec §4 `conversations`/`messages`).
/// Demo models are mutable.

class Message {
  Message({
    required this.id,
    required this.senderIsMe,
    required this.senderName,
    required this.body,
    required this.at,
    this.isImage = false,
  });

  final String id;
  final bool senderIsMe;
  final String senderName;
  String body;
  DateTime at;
  final bool isImage;
}

class Conversation {
  Conversation({
    required this.id,
    required this.counterpartName,
    this.propertyTitle,
    this.propertyId,
    List<Message>? messages,
    this.unreadCount = 0,
    this.typing = false,
  }) : messages = messages ?? <Message>[];

  final String id;
  String counterpartName;
  String? propertyTitle;
  String? propertyId;
  List<Message> messages;
  int unreadCount;
  bool typing;

  String get initials {
    final parts =
        counterpartName.split(' ').where((w) => w.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return parts.map((w) => w[0]).take(2).join().toUpperCase();
  }

  Message? get lastMessage =>
      messages.isEmpty ? null : messages.last;
}

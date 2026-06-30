class Message {
  final String id;
  final String sender; // 'me' | 'other'
  final String text;
  final String timestamp;

  /// The in-world calendar day this message belongs to, as 'yyyy-MM-dd'.
  /// Used to draw "Today" / "Yesterday" date separators in the transcript.
  /// Null for legacy messages with no recorded day.
  final String? day;

  const Message({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.day,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'sender': sender,
        'text': text,
        'timestamp': timestamp,
        if (day != null) 'day': day,
      };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: json['id'] as String,
        sender: json['sender'] as String,
        text: json['text'] as String,
        timestamp: json['timestamp'] as String,
        day: json['day'] as String?,
      );
}

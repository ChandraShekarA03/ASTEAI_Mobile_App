class AppMessage {
  const AppMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.createdAt,
    this.attachmentUrl,
    this.isVoice = false,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final String? attachmentUrl;
  final bool isVoice;

  factory AppMessage.fromJson(Map<String, dynamic> json) {
    return AppMessage(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      senderId: json['sender_id'] as String,
      text: json['text'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      attachmentUrl: json['attachment_url'] as String?,
      isVoice: json['is_voice'] as bool? ?? false,
    );
  }
}

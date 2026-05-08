import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_message.dart';

class MessageRepository {
  MessageRepository(this.client);

  final SupabaseClient client;

  Future<List<AppMessage>> listMessages({required String conversationId}) async {
    final rows = await client
        .from('messages')
        .select()
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true);

    return (rows as List).map((row) => AppMessage.fromJson(Map<String, dynamic>.from(row as Map))).toList();
  }

  Future<void> markAsRead({required String conversationId, required String userId}) async {
    await client.from('conversations').update({
      'unread_count': 0,
    }).eq('id', conversationId).eq('user_id', userId);
  }

  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
    String? attachmentUrl,
  }) async {
    await client.from('messages').insert({
      'conversation_id': conversationId,
      'sender_id': senderId,
      'text': text,
      'attachment_url': attachmentUrl,
    });

    // Update sender's conversation row
    await client.from('conversations').update({
      'last_message': text,
      'last_message_time': DateTime.now().toIso8601String(),
    }).eq('id', conversationId).eq('user_id', senderId);

    // Update recipient's conversation row (increment unread)
    // Note: This assumes we know the recipientId. For simplicity in this demo,
    // we'll try to update any row with this conversationId that IS NOT the sender.
    await client.rpc('increment_unread_count', params: {
      'p_conversation_id': conversationId,
      'p_sender_id': senderId,
      'p_message': text,
    });
  }

  Stream<List<AppMessage>> subscribeToMessages({required String conversationId}) {
    return client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true)
        .map((rows) => rows.map((row) => AppMessage.fromJson(Map<String, dynamic>.from(row))).toList());
  }
}

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/conversation.dart';

class ConversationRepository {
  ConversationRepository(this.client);

  final SupabaseClient client;

  Future<List<Conversation>> listConversations({required String userId}) async {
    final rows = await client
        .from('conversations')
        .select('id, participant_id, participant_name, last_message, last_message_time, unread_count, avatar_url')
        .eq('user_id', userId)
        .order('last_message_time', ascending: false);

    return (rows as List)
        .map((row) => Conversation.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }
}

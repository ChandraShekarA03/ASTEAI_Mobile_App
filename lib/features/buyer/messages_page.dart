import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/models/app_session.dart';
import '../../core/models/conversation.dart';
import '../../core/services/conversation_repository.dart';
import '../../core/services/supabase_bootstrap.dart';
import '../session/session_controller.dart';
import '../shared/chat_page.dart';

final conversationsProvider = FutureProvider.autoDispose<List<Conversation>>((ref) async {
  final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();

  if (session.userId == null) {
    return _demoConversations();
  }

  if (!SupabaseBootstrap.isConfigured) {
    return _demoConversations();
  }

  return ConversationRepository(Supabase.instance.client).listConversations(userId: session.userId!);
});

List<Conversation> _demoConversations() => [
  Conversation(
    id: '1',
    participantId: 'expert-1',
    participantName: 'Sarah K.',
    lastMessage: 'Sent revised milestone plan',
    lastMessageTime: DateTime.now().subtract(const Duration(hours: 12)),
    unreadCount: 0,
  ),
  Conversation(
    id: '2',
    participantId: 'expert-2',
    participantName: 'Design Ops',
    lastMessage: 'Asked for approval on the latest draft.',
    lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
    unreadCount: 1,
  ),
];

class BuyerMessagesPage extends ConsumerWidget {
  const BuyerMessagesPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsAsync = ref.watch(conversationsProvider);
    final body = conversationsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Card(
          margin: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded),
                const SizedBox(height: 8),
                const Text('Could not load messages'),
                const SizedBox(height: 8),
                Text(error.toString(), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
      data: (conversations) {
        if (conversations.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.mail_outline_rounded, size: 64, color: Theme.of(context).colorScheme.outline),
                const SizedBox(height: 16),
                Text('No messages yet', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('Start a conversation with an expert', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: embedded,
          physics: embedded ? const NeverScrollableScrollPhysics() : null,
          padding: const EdgeInsets.all(16),
          itemCount: conversations.length,
          itemBuilder: (context, index) {
            final conversation = conversations[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ChatPage(conversation: conversation),
                    ),
                  );
                },
                contentPadding: const EdgeInsets.all(12),
                leading: Stack(
                  children: [
                    CircleAvatar(
                      child: Text(conversation.participantName.characters.first.toUpperCase()),
                    ),
                    if (conversation.unreadCount > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.error,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                          child: Text(
                            conversation.unreadCount.toString(),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onError,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
                title: Text(conversation.participantName),
                subtitle: Text(
                  conversation.lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(
                  _formatTime(conversation.lastMessageTime),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            );
          },
        );
      },
    );

    if (embedded) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(conversationsProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: body,
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.month}/${dateTime.day}';
    }
  }
}

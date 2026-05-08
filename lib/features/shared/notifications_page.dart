import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models/app_notification.dart';
import '../../core/models/app_session.dart';
import '../../core/services/notification_repository.dart';
import '../../core/services/supabase_bootstrap.dart';
import '../session/session_controller.dart';

final notificationsProvider = FutureProvider.autoDispose<List<AppNotification>>((ref) async {
  final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();
  if (session.userId == null) return _demoNotifications();
  if (!SupabaseBootstrap.isConfigured) return _demoNotifications();
  
  return NotificationRepository(Supabase.instance.client).listNotifications(userId: session.userId!);
});

List<AppNotification> _demoNotifications() => [
  AppNotification(
    id: 'n1',
    userId: 'u1',
    title: 'Proposal Accepted',
    body: 'Sarah K. has accepted your project proposal.',
    type: 'success',
    isRead: false,
    createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
  ),
  AppNotification(
    id: 'n2',
    userId: 'u1',
    title: 'New Message',
    body: 'You have a new message from Design Ops.',
    type: 'info',
    isRead: true,
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
  ),
];

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () {
              // TODO: Mark all as read
            },
            child: const Text('Mark all as read'),
          ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (notifications) {
          if (notifications.isEmpty) {
            return const Center(child: Text('All caught up!'));
          }

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final n = notifications[index];
              return ListTile(
                leading: _buildIcon(n.type, n.isRead),
                title: Text(n.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold)),
                subtitle: Text(n.body),
                trailing: Text(
                  '${n.createdAt.hour}:${n.createdAt.minute.toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                onTap: () {
                  // TODO: Mark as read and navigate
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildIcon(String type, bool isRead) {
    IconData iconData;
    Color color;

    switch (type) {
      case 'success':
        iconData = Icons.check_circle_outline_rounded;
        color = Colors.green;
        break;
      case 'warning':
        iconData = Icons.warning_amber_rounded;
        color = Colors.orange;
        break;
      case 'error':
        iconData = Icons.error_outline_rounded;
        color = Colors.red;
        break;
      default:
        iconData = Icons.info_outline_rounded;
        color = Colors.blue;
    }

    return Icon(iconData, color: isRead ? color.withValues(alpha: 0.5) : color);
  }
}

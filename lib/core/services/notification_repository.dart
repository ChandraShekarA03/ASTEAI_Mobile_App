import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_notification.dart';

class NotificationRepository {
  NotificationRepository(this.client);

  final SupabaseClient client;

  Future<List<AppNotification>> listNotifications({required String userId}) async {
    final rows = await client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (rows as List).map((row) => AppNotification.fromJson(Map<String, dynamic>.from(row as Map))).toList();
  }

  Future<void> markAsRead({required String notificationId}) async {
    await client.from('notifications').update({'is_read': true}).eq('id', notificationId);
  }

  Future<void> markAllAsRead({required String userId}) async {
    await client.from('notifications').update({'is_read': true}).eq('user_id', userId);
  }
}

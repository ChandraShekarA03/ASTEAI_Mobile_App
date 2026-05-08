import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_session.dart';
import '../models/user_role.dart';

class SupabaseProfileRepository {
  SupabaseProfileRepository(this.client);

  final SupabaseClient client;

  Future<AppSession?> loadSession(String userId) async {
    final row = await client
        .from('profiles')
        .select('id, role, account_status, is_verified, language_code, currency_code, last_route, onboarding_completed')
        .eq('id', userId)
        .maybeSingle();

    if (row == null) {
      return null;
    }

    return _mapRow(row, userId: userId);
  }

  Future<void> upsertSession(AppSession session) async {
    if (session.userId == null) {
      return;
    }

    await client.from('profiles').upsert({
      'id': session.userId,
      'role': session.role.name,
      'account_status': session.status.name,
      'is_verified': session.isVerified,
      'language_code': session.languageCode,
      'currency_code': session.currencyCode,
      'last_route': session.lastRoute,
      'onboarding_completed': session.hasCompletedOnboarding,
      'updated_at': DateTime.now().toIso8601String(),
    }, onConflict: 'id');
  }

  Future<List<AppSession>> listExperts() async {
    final rows = await client
        .from('profiles')
        .select('id, role, account_status, is_verified, language_code, currency_code, last_route, onboarding_completed')
        .eq('role', 'expert')
        .eq('account_status', 'active');

    return (rows as List).map((row) => _mapRow(Map<String, dynamic>.from(row), userId: row['id'] as String)).toList();
  }

  Future<List<AppSession>> listPendingProfiles() async {
    final rows = await client
        .from('profiles')
        .select('id, role, account_status, is_verified, language_code, currency_code, last_route, onboarding_completed')
        .eq('account_status', 'pendingApproval');

    return (rows as List).map((row) => _mapRow(Map<String, dynamic>.from(row), userId: row['id'] as String)).toList();
  }

  Future<void> updateProfileStatus({
    required String userId,
    required String status,
    bool? isVerified,
  }) async {
    await client.from('profiles').update({
      'account_status': status,
      if (isVerified != null) 'is_verified': isVerified,
    }).eq('id', userId);
  }

  AppSession _mapRow(Map<String, dynamic> row, {required String userId}) {
    return AppSession(
      userId: userId,
      role: _parseRole(row['role'] as String?),
      status: _parseStatus(row['account_status'] as String?),
      isVerified: row['is_verified'] as bool? ?? false,
      languageCode: row['language_code'] as String? ?? 'en',
      currencyCode: row['currency_code'] as String? ?? 'USD',
      lastRoute: row['last_route'] as String? ?? '/',
      hasCompletedOnboarding: row['onboarding_completed'] as bool? ?? false,
    );
  }

  UserRole _parseRole(String? value) {
    switch (value) {
      case 'buyer':
        return UserRole.buyer;
      case 'expert':
        return UserRole.expert;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.buyer;
    }
  }

  AccountStatus _parseStatus(String? value) {
    switch (value) {
      case 'pendingApproval':
        return AccountStatus.pendingApproval;
      case 'active':
        return AccountStatus.active;
      case 'suspended':
        return AccountStatus.suspended;
      case 'banned':
        return AccountStatus.banned;
      case 'deleted':
        return AccountStatus.deleted;
      default:
        return AccountStatus.active;
    }
  }
}

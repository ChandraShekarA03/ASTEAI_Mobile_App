import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/models/app_session.dart';
import '../../core/models/user_role.dart';
import '../../core/services/supabase_bootstrap.dart';
import '../../core/services/supabase_profile_repository.dart';
import '../../core/services/session_store.dart';

final supabaseAuthStateProvider = StreamProvider<AuthState>((ref) {
  if (!SupabaseBootstrap.isConfigured) {
    return const Stream<AuthState>.empty();
  }

  return Supabase.instance.client.auth.onAuthStateChange;
});

final sessionStoreProvider = Provider<SessionStore>((ref) => SessionStore());

final sessionControllerProvider = AsyncNotifierProvider<SessionController, AppSession>(
  SessionController.new,
);

class SessionController extends AsyncNotifier<AppSession> {
  @override
  Future<AppSession> build() async {
    ref.listen(supabaseAuthStateProvider, (previous, next) {
      ref.invalidateSelf();
    });

    final store = ref.read(sessionStoreProvider);
    final cached = await store.load();

    if (!SupabaseBootstrap.isConfigured) {
      return cached;
    }

    final client = Supabase.instance.client;
    final authUser = client.auth.currentUser;

    if (authUser == null) {
      return cached;
    }

    final repository = SupabaseProfileRepository(client);
    final remote = await repository.loadSession(authUser.id);

    if (remote != null) {
      await store.save(remote);
      return remote;
    }

    final Map<String, dynamic> metadata = authUser.userMetadata ?? <String, dynamic>{};
    final merged = cached.copyWith(
      userId: authUser.id,
      role: _roleFromMetadata(metadata['role'] as String?) ?? cached.role,
      status: _statusFromMetadata(metadata['account_status'] as String?) ?? AccountStatus.active,
      isVerified: metadata['is_verified'] as bool? ?? cached.isVerified,
      languageCode: metadata['language_code'] as String? ?? cached.languageCode,
      currencyCode: metadata['currency_code'] as String? ?? cached.currencyCode,
      lastRoute: metadata['last_route'] as String? ?? cached.lastRoute,
      hasCompletedOnboarding: metadata['onboarding_completed'] as bool? ?? cached.hasCompletedOnboarding,
    );

    await store.save(merged);
    return merged;
  }

  Future<void> signInAs(UserRole role) async {
    state = const AsyncLoading();
    final current = await future;
    final isVerified = role != UserRole.expert;
    final status = role == UserRole.expert ? AccountStatus.pendingApproval : AccountStatus.active;
    final next = current.copyWith(
      userId: 'demo-${role.name}',
      role: role,
      status: status,
      isVerified: isVerified,
      lastRoute: _routeForRole(role),
    );
    await ref.read(sessionStoreProvider).save(next);
    state = AsyncData(next);
  }

  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    if (!SupabaseBootstrap.isConfigured) {
      throw StateError('Supabase is not configured.');
    }

    await Supabase.instance.client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signInWithEmailOtp({
    required String email,
  }) async {
    if (!SupabaseBootstrap.isConfigured) {
      throw StateError('Supabase is not configured.');
    }

    await Supabase.instance.client.auth.signInWithOtp(email: email);
  }

  Future<void> verifyEmailOtp({
    required String email,
    required String token,
  }) async {
    if (!SupabaseBootstrap.isConfigured) {
      throw StateError('Supabase is not configured.');
    }

    await Supabase.instance.client.auth.verifyOTP(
      email: email,
      token: token,
      type: OtpType.email,
    );
  }

  Future<void> signInWithOAuth(OAuthProvider provider) async {
    if (!SupabaseBootstrap.isConfigured) {
      throw StateError('Supabase is not configured.');
    }

    await Supabase.instance.client.auth.signInWithOAuth(
      provider,
      redirectTo: 'asteai://auth-callback',
    );
  }

  Future<String> enrollTotpFactor({required String friendlyName}) async {
    if (!SupabaseBootstrap.isConfigured) {
      throw StateError('Supabase is not configured.');
    }

    final response = await Supabase.instance.client.auth.mfa.enroll(
      factorType: FactorType.totp,
      issuer: 'ASTEAI',
      friendlyName: friendlyName,
    );

    final secret = response.totp?.secret;
    if (secret == null) {
      return 'TOTP factor enrolled, but no secret was returned.';
    }

    return 'TOTP factor enrolled. Secret: $secret';
  }

  Future<String> challengeTotpFactor({required String factorId}) async {
    if (!SupabaseBootstrap.isConfigured) {
      throw StateError('Supabase is not configured.');
    }

    final response = await Supabase.instance.client.auth.mfa.challenge(
      factorId: factorId,
    );

    return 'Challenge created. Expires at ${response.expiresAt.toIso8601String()}';
  }

  Future<String> verifyTotpFactor({
    required String factorId,
    required String challengeId,
    required String code,
  }) async {
    if (!SupabaseBootstrap.isConfigured) {
      throw StateError('Supabase is not configured.');
    }

    final response = await Supabase.instance.client.auth.mfa.verify(
      factorId: factorId,
      challengeId: challengeId,
      code: code,
    );

    return 'MFA verified with ${response.tokenType} token.';
  }

  Future<String> currentAuthenticatorAssuranceLevel() async {
    if (!SupabaseBootstrap.isConfigured) {
      throw StateError('Supabase is not configured.');
    }

    final level = Supabase.instance.client.auth.mfa.getAuthenticatorAssuranceLevel();
    final current = level.currentLevel?.name ?? 'none';
    final next = level.nextLevel?.name ?? 'none';
    return 'Current AAL: $current, next AAL: $next';
  }

  Future<void> signUpWithEmailPassword({
    required String email,
    required String password,
    required UserRole role,
    required String languageCode,
    required String currencyCode,
  }) async {
    if (!SupabaseBootstrap.isConfigured) {
      throw StateError('Supabase is not configured.');
    }

    final response = await Supabase.instance.client.auth.signUp(
      email: email,
      password: password,
      data: <String, dynamic>{
        'role': role.name,
        'account_status': AccountStatus.pendingApproval.name,
        'is_verified': role != UserRole.expert,
        'language_code': languageCode,
        'currency_code': currencyCode,
        'last_route': _routeForRole(role),
        'onboarding_completed': false,
      },
    );

    final user = response.user ?? Supabase.instance.client.auth.currentUser;
    if (user == null) {
      return;
    }

    final session = AppSession(
      userId: user.id,
      role: role,
      status: role == UserRole.expert ? AccountStatus.pendingApproval : AccountStatus.active,
      isVerified: role != UserRole.expert,
      languageCode: languageCode,
      currencyCode: currencyCode,
      lastRoute: _routeForRole(role),
      hasCompletedOnboarding: false,
    );
    await SupabaseProfileRepository(Supabase.instance.client).upsertSession(session);
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    if (!SupabaseBootstrap.isConfigured) {
      throw StateError('Supabase is not configured.');
    }

    await Supabase.instance.client.auth.resetPasswordForEmail(email);
  }

  Future<void> signOut() async {
    final current = await future;
    const baseSession = AppSession.anonymous();
    final next = baseSession.copyWith(
      languageCode: current.languageCode,
      currencyCode: current.currencyCode,
      lastRoute: current.lastRoute,
    );
    await ref.read(sessionStoreProvider).clear();
    await ref.read(sessionStoreProvider).save(next);

    if (SupabaseBootstrap.isConfigured) {
      await Supabase.instance.client.auth.signOut();
    }

    state = AsyncData(next);
  }

  Future<void> deleteCurrentAccount() async {
    final current = await future;
    if (!SupabaseBootstrap.isConfigured || current.userId == null) {
      return;
    }

    try {
      // In a real app, you might want to call a RPC or Edge Function to handle deletion
      // as deleting from auth.users requires admin privileges.
      // For this demo, we'll just sign out and clear local state.
      await Supabase.instance.client.auth.signOut();
      await ref.read(sessionStoreProvider).clear();
      state = const AsyncData(AppSession.anonymous());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updatePreferences({String? languageCode, String? currencyCode}) async {
    final current = await future;
    final next = current.copyWith(
      languageCode: languageCode,
      currencyCode: currencyCode,
    );
    await ref.read(sessionStoreProvider).save(next);

    if (SupabaseBootstrap.isConfigured && next.userId != null) {
      await SupabaseProfileRepository(Supabase.instance.client).upsertSession(next);
    }

    state = AsyncData(next);
  }

  Future<void> updateRole(UserRole role) async {
    final current = await future;
    if (current.userId == null) {
      throw StateError('Cannot change role before signing in.');
    }

    final isVerified = role != UserRole.expert;
    final status = role == UserRole.expert ? AccountStatus.pendingApproval : AccountStatus.active;
    final next = current.copyWith(
      role: role,
      status: status,
      isVerified: isVerified,
      lastRoute: _routeForRole(role),
    );

    await ref.read(sessionStoreProvider).save(next);

    if (SupabaseBootstrap.isConfigured) {
      await SupabaseProfileRepository(Supabase.instance.client).upsertSession(next);
    }

    state = AsyncData(next);
  }

  Future<void> updateLastRoute(String route) async {
    if (route.isEmpty) {
      return;
    }

    final current = await future;
    if (current.lastRoute == route) {
      return;
    }

    final next = current.copyWith(lastRoute: route);
    await ref.read(sessionStoreProvider).save(next);

    if (SupabaseBootstrap.isConfigured && next.userId != null) {
      await SupabaseProfileRepository(Supabase.instance.client).upsertSession(next);
    }

    state = AsyncData(next);
  }

  String _routeForRole(UserRole role) {
    switch (role) {
      case UserRole.buyer:
        return '/buyer';
      case UserRole.expert:
        return '/expert';
      case UserRole.admin:
        return '/admin';
      case UserRole.anonymous:
        return '/';
    }
  }

  UserRole? _roleFromMetadata(String? value) {
    switch (value) {
      case 'buyer':
        return UserRole.buyer;
      case 'expert':
        return UserRole.expert;
      case 'admin':
        return UserRole.admin;
      default:
        return null;
    }
  }

  AccountStatus? _statusFromMetadata(String? value) {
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
        return null;
    }
  }

  Future<void> updateLanguage(String code) async {
    await updatePreferences(languageCode: code);
  }

  Future<void> updateCurrency(String code) async {
    await updatePreferences(currencyCode: code);
  }
}

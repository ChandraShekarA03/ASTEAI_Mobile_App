import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_session.dart';
import '../models/user_role.dart';

class SessionStore {
  static const _roleKey = 'asteai.role';
  static const _languageKey = 'asteai.language';
  static const _currencyKey = 'asteai.currency';
  static const _routeKey = 'asteai.lastRoute';
  static const _onboardingKey = 'asteai.onboarding';

  Future<AppSession> load() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(_roleKey) == false) {
      return const AppSession.anonymous();
    }

    const baseSession = AppSession.anonymous();

    final role = _roleFromString(prefs.getString(_roleKey));
    final languageCode = prefs.getString(_languageKey) ?? 'en';
    final currencyCode = prefs.getString(_currencyKey) ?? 'USD';
    final lastRoute = prefs.getString(_routeKey) ?? '/';
    final hasCompletedOnboarding = prefs.getBool(_onboardingKey) ?? false;

    return baseSession.copyWith(
      role: role,
      languageCode: languageCode,
      currencyCode: currencyCode,
      lastRoute: lastRoute,
      hasCompletedOnboarding: hasCompletedOnboarding,
    );
  }

  Future<void> save(AppSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_roleKey, session.role.name);
    await prefs.setString(_languageKey, session.languageCode);
    await prefs.setString(_currencyKey, session.currencyCode);
    await prefs.setString(_routeKey, session.lastRoute);
    await prefs.setBool(_onboardingKey, session.hasCompletedOnboarding);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_roleKey);
    await prefs.remove(_languageKey);
    await prefs.remove(_currencyKey);
    await prefs.remove(_routeKey);
    await prefs.remove(_onboardingKey);
  }

  UserRole _roleFromString(String? value) {
    switch (value) {
      case 'buyer':
        return UserRole.buyer;
      case 'expert':
        return UserRole.expert;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.anonymous;
    }
  }
}

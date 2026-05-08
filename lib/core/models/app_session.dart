import 'user_role.dart';

enum AccountStatus {
  anonymous,
  pendingApproval,
  active,
  suspended,
  banned,
  deleted,
}

class AppSession {
  const AppSession({
    required this.userId,
    required this.role,
    required this.status,
    required this.isVerified,
    required this.languageCode,
    required this.currencyCode,
    required this.lastRoute,
    required this.hasCompletedOnboarding,
  });

  const AppSession.anonymous()
      : userId = null,
        role = UserRole.anonymous,
        status = AccountStatus.anonymous,
        isVerified = false,
        languageCode = 'en',
        currencyCode = 'USD',
        lastRoute = '/',
        hasCompletedOnboarding = false;

  final String? userId;
  final UserRole role;
  final AccountStatus status;
  final bool isVerified;
  final String languageCode;
  final String currencyCode;
  final String lastRoute;
  final bool hasCompletedOnboarding;

  bool get isAuthenticated => userId != null;

  bool get isAccessBlocked => status == AccountStatus.suspended || status == AccountStatus.banned;

  bool canAccessRoute(String location) {
    if (status == AccountStatus.deleted) {
      return location == '/' || location == '/auth';
    }

    if (isAccessBlocked) {
      return location == '/blocked';
    }

    switch (location) {
      case '/':
      case '/auth':
        return !isAuthenticated;
      case '/buyer':
        return role == UserRole.buyer;
      case '/expert':
        return role == UserRole.expert;
      case '/admin':
        return role == UserRole.admin;
      case '/blocked':
        return false;
      default:
        return false;
    }
  }

  String get workspaceRoute {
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

  AppSession copyWith({
    String? userId,
    UserRole? role,
    AccountStatus? status,
    bool? isVerified,
    String? languageCode,
    String? currencyCode,
    String? lastRoute,
    bool? hasCompletedOnboarding,
  }) {
    return AppSession(
      userId: userId ?? this.userId,
      role: role ?? this.role,
      status: status ?? this.status,
      isVerified: isVerified ?? this.isVerified,
      languageCode: languageCode ?? this.languageCode,
      currencyCode: currencyCode ?? this.currencyCode,
      lastRoute: lastRoute ?? this.lastRoute,
      hasCompletedOnboarding: hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/app_session.dart';
import '../../core/models/user_role.dart';
import '../../core/models/workspace_permissions.dart';
import '../auth/auth_gate.dart';
import '../auth/auth_callback_page.dart';
import '../blocked/account_blocked_page.dart';
import '../blocked/verification_required_page.dart';
import '../home/public_landing_page.dart';
import '../home/pricing_page.dart';
import '../home/how_it_works_page.dart';
import '../home/about_page.dart';
import '../home/contact_page.dart';
import '../home/careers_page.dart';
import '../home/blog_page.dart';
import '../home/legal_page.dart';
import '../shell/admin_shell.dart';
import '../shell/buyer_shell.dart';
import '../shell/expert_shell.dart';
import 'session_controller.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: _GoRouterRefreshNotifier(ref),
    observers: <NavigatorObserver>[
      _RouteMemoryObserver((route) => ref.read(sessionControllerProvider.notifier).updateLastRoute(route)),
    ],
    redirect: (context, state) {
      final session = ref.read(sessionControllerProvider).valueOrNull;
      if (session == null) {
        return null;
      }

      final location = state.matchedLocation;
      if (session.status == AccountStatus.deleted && location != '/auth') {
        return '/auth';
      }

      if (session.isAccessBlocked && location != '/blocked') {
        return '/blocked';
      }

      if (session.isAuthenticated && location == '/auth-callback') {
        return _postAuthRoute(session, state);
      }

      if (session.isAuthenticated && (location == '/' || location == '/auth')) {
        return _postAuthRoute(session, state);
      }

      if (location == '/upgrade' && session.status == AccountStatus.active) {
        return session.workspaceRoute;
      }

      final routeGuard = _guardWorkspaceLocation(session, location);
      if (routeGuard != null) {
        return routeGuard;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'landing',
        builder: (context, state) => const PublicLandingPage(),
      ),
      GoRoute(
        path: '/pricing',
        name: 'pricing',
        builder: (context, state) => const PricingPage(),
      ),
      GoRoute(
        path: '/how-it-works',
        name: 'howItWorks',
        builder: (context, state) => const HowItWorksPage(),
      ),
      GoRoute(
        path: '/about',
        name: 'about',
        builder: (context, state) => const AboutPage(),
      ),
      GoRoute(
        path: '/contact',
        name: 'contact',
        builder: (context, state) => const ContactPage(),
      ),
      GoRoute(
        path: '/careers',
        name: 'careers',
        builder: (context, state) => const CareersPage(),
      ),
      GoRoute(
        path: '/blog',
        name: 'blog',
        builder: (context, state) => const BlogPage(),
      ),
      GoRoute(
        path: '/legal',
        name: 'legal',
        builder: (context, state) => const LegalPage(),
      ),
      GoRoute(
        path: '/auth',
        name: 'auth',
        builder: (context, state) => const AuthGate(),
      ),
      GoRoute(
        path: '/auth-callback',
        name: 'authCallback',
        builder: (context, state) => const AuthCallbackPage(),
      ),
      GoRoute(
        path: '/blocked',
        name: 'blocked',
        builder: (context, state) => const AccountBlockedPage(),
      ),
      GoRoute(
        path: '/upgrade',
        name: 'upgrade',
        builder: (context, state) => const VerificationRequiredPage(),
      ),
      GoRoute(
        path: '/buyer',
        name: 'buyerHome',
        builder: (context, state) => const BuyerShell(initialIndex: 0),
      ),
      GoRoute(
        path: '/buyer/projects',
        name: 'buyerProjects',
        builder: (context, state) => const BuyerShell(initialIndex: 1),
      ),
      GoRoute(
        path: '/buyer/proposals',
        name: 'buyerProposals',
        builder: (context, state) => const BuyerShell(initialIndex: 2),
      ),
      GoRoute(
        path: '/buyer/messages',
        name: 'buyerMessages',
        builder: (context, state) => const BuyerShell(initialIndex: 3),
      ),
      GoRoute(
        path: '/buyer/wallet',
        name: 'buyerWallet',
        builder: (context, state) => const BuyerShell(initialIndex: 4),
      ),
      GoRoute(
        path: '/expert',
        name: 'expertHome',
        builder: (context, state) => const ExpertShell(initialIndex: 0),
      ),
      GoRoute(
        path: '/expert/proposals',
        name: 'expertProposals',
        builder: (context, state) => const ExpertShell(initialIndex: 1),
      ),
      GoRoute(
        path: '/expert/opportunities',
        name: 'expertOpportunities',
        builder: (context, state) => const ExpertShell(initialIndex: 2),
      ),
      GoRoute(
        path: '/expert/services',
        name: 'expertServices',
        builder: (context, state) => const ExpertShell(initialIndex: 3),
      ),
      GoRoute(
        path: '/expert/earnings',
        name: 'expertEarnings',
        builder: (context, state) => const ExpertShell(initialIndex: 4),
      ),
      GoRoute(
        path: '/admin',
        name: 'adminHome',
        builder: (context, state) => const AdminShell(initialIndex: 0),
      ),
      GoRoute(
        path: '/admin/users',
        name: 'adminUsers',
        builder: (context, state) => const AdminShell(initialIndex: 1),
      ),
      GoRoute(
        path: '/admin/finance',
        name: 'adminFinance',
        builder: (context, state) => const AdminShell(initialIndex: 2),
      ),
      GoRoute(
        path: '/admin/analytics',
        name: 'adminAnalytics',
        builder: (context, state) => const AdminShell(initialIndex: 3),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});

class _GoRouterRefreshNotifier extends ChangeNotifier {
  _GoRouterRefreshNotifier(Ref ref) {
    _subscription = ref.listen<AsyncValue<AppSession>>(sessionControllerProvider, (previous, next) {
      notifyListeners();
    });
  }

  late final ProviderSubscription<AsyncValue<AppSession>> _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}

class _RouteMemoryObserver extends NavigatorObserver {
  _RouteMemoryObserver(this._onRouteChanged);

  final void Function(String route) _onRouteChanged;
  String? _lastTrackedRoute;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _sync(route);
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _sync(previousRoute ?? route);
    super.didPop(route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _sync(newRoute ?? oldRoute);
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }

  void _sync(Route<dynamic>? route) {
    final routeName = route?.settings.name;
    final routePath = _routePathFromName(routeName);
    if (routePath == null || routePath == _lastTrackedRoute) {
      return;
    }

    _lastTrackedRoute = routePath;
    _onRouteChanged(routePath);
  }
}

String? _routePathFromName(String? routeName) {
  switch (routeName) {
    case 'landing':
      return '/';
    case 'pricing':
      return '/pricing';
    case 'howItWorks':
      return '/how-it-works';
    case 'about':
      return '/about';
    case 'contact':
      return '/contact';
    case 'careers':
      return '/careers';
    case 'blog':
      return '/blog';
    case 'legal':
      return '/legal';
    case 'auth':
      return '/auth';
    case 'authCallback':
      return '/auth-callback';
    case 'blocked':
      return '/blocked';
    case 'upgrade':
      return '/upgrade';
    case 'buyerHome':
      return '/buyer';
    case 'buyerProjects':
      return '/buyer/projects';
    case 'buyerProposals':
      return '/buyer/proposals';
    case 'buyerMessages':
      return '/buyer/messages';
    case 'buyerWallet':
      return '/buyer/wallet';
    case 'expertHome':
      return '/expert';
    case 'expertProposals':
      return '/expert/proposals';
    case 'expertOpportunities':
      return '/expert/opportunities';
    case 'expertServices':
      return '/expert/services';
    case 'expertEarnings':
      return '/expert/earnings';
    case 'adminHome':
      return '/admin';
    case 'adminUsers':
      return '/admin/users';
    case 'adminFinance':
      return '/admin/finance';
    case 'adminAnalytics':
      return '/admin/analytics';
    default:
      return null;
  }
}

String? _guardWorkspaceLocation(AppSession session, String location) {
  if (session.status == AccountStatus.deleted) {
    return location == '/auth' ? null : '/auth';
  }

  if (session.isAccessBlocked) {
    return location == '/blocked' ? null : '/blocked';
  }

  switch (location) {
    case '/buyer':
      return _roleGuard(session, UserRole.buyer);
    case '/buyer/projects':
      return _capabilityGuard(session, UserRole.buyer, WorkspaceCapability.projects);
    case '/buyer/proposals':
      return _capabilityGuard(session, UserRole.buyer, WorkspaceCapability.proposals);
    case '/buyer/messages':
      return _capabilityGuard(session, UserRole.buyer, WorkspaceCapability.messages);
    case '/buyer/wallet':
      return _capabilityGuard(session, UserRole.buyer, WorkspaceCapability.wallet);
    case '/expert':
      return _roleGuard(session, UserRole.expert);
    case '/expert/proposals':
      return _capabilityGuard(session, UserRole.expert, WorkspaceCapability.proposals);
    case '/expert/opportunities':
      return _capabilityGuard(session, UserRole.expert, WorkspaceCapability.proposals);
    case '/expert/services':
      return _capabilityGuard(session, UserRole.expert, WorkspaceCapability.services);
    case '/expert/earnings':
      return _capabilityGuard(session, UserRole.expert, WorkspaceCapability.wallet);
    case '/admin':
      return _roleGuard(session, UserRole.admin);
    case '/admin/users':
      return _capabilityGuard(session, UserRole.admin, WorkspaceCapability.users);
    case '/admin/finance':
      return _capabilityGuard(session, UserRole.admin, WorkspaceCapability.finance);
    case '/admin/analytics':
      return _capabilityGuard(session, UserRole.admin, WorkspaceCapability.analytics);
    default:
      return null;
  }
}

String _postAuthRoute(AppSession session, GoRouterState state) {
  final requestedRoute = state.uri.queryParameters['next'];
  if (requestedRoute == null || requestedRoute.isEmpty) {
    return session.workspaceRoute;
  }

  final restoredRoute = Uri.decodeComponent(requestedRoute);
  final guardedRoute = _guardWorkspaceLocation(session, restoredRoute);
  if (guardedRoute != null) {
    return guardedRoute;
  }

  if (session.canAccessRoute(restoredRoute) ||
      restoredRoute.startsWith('/buyer/') ||
      restoredRoute.startsWith('/expert/') ||
      restoredRoute.startsWith('/admin/')) {
    return restoredRoute;
  }

  return session.workspaceRoute;
}

String? _roleGuard(AppSession session, UserRole role) {
  if (!session.isAuthenticated) {
    return '/auth';
  }

  if (session.role != role) {
    return session.workspaceRoute;
  }

  return null;
}

String? _capabilityGuard(AppSession session, UserRole role, WorkspaceCapability capability) {
  final roleGuard = _roleGuard(session, role);
  if (roleGuard != null) {
    return roleGuard;
  }

  if (!WorkspacePermissions.canAccess(session, capability)) {
    return '/upgrade';
  }

  return null;
}

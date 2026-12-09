import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers.dart';
import 'theme/colors.dart';
import 'theme/text_styles.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/onboarding_screen.dart';
import '../features/auth/presentation/splash_screen.dart';
import '../features/booking/presentation/buyer_form_screen.dart';
import '../features/booking/presentation/order_summary_screen.dart';
import '../features/booking/presentation/ticket_category_screen.dart';
import '../features/events/presentation/event_detail_screen.dart';
import '../features/events/presentation/event_discovery_screen.dart';
import '../features/events/presentation/event_list_screen.dart';
import '../features/payment/presentation/payment_method_screen.dart';
import '../features/payment/presentation/payment_success_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/tickets/presentation/my_tickets_screen.dart';
import '../features/tickets/presentation/ticket_detail_screen.dart';
import '../features/validator/presentation/validator_event_select_screen.dart';
import '../features/validator/presentation/validator_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'shell');

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    _ref.listen(authStateProvider, (_, __) => notifyListeners());
    _ref.listen(guestUserProvider, (_, __) => notifyListeners());
    _ref.listen(currentUserProfileProvider, (_, __) => notifyListeners());
    _ref.listen(isPanitiaModeProvider, (_, __) => notifyListeners());
  }

  String? redirect(BuildContext context, GoRouterState state) {
    final guest = _ref.read(guestUserProvider);
    final authState = _ref.read(authStateProvider);
    final user = authState.valueOrNull;
    final profile = _ref.read(currentUserProfileProvider).valueOrNull;
    final isPanitiaMode = _ref.read(isPanitiaModeProvider);
    final isPanitia = isPanitiaMode || (profile?.isPanitia ?? false);
    final loc = state.matchedLocation;
    final isSplash = loc == '/';
    final isLogin = loc == '/login';
    final isOnboarding = loc == '/onboarding';

    // Allow splash to perform its own flow without preemption
    if (isSplash) {
      return null;
    }

    // While auth status is loading, hold off redirect
    if (authState.isLoading) {
      return null;
    }

    // Unauthenticated user: only /, /onboarding, and /login are allowed
    if (user == null && guest == null) {
      if (isOnboarding || isLogin) return null;
      return '/onboarding';
    }
    // Authenticated user trying to access /login: redirect to /validator or /home
    if (isLogin) {
      return isPanitia ? '/validator' : '/home';
    }

    // Non-panitia attempting to visit validator routes: redirect to /home
    if (loc.startsWith('/validator')) {
      if (!isPanitia) {
        return '/home';
      }
    }

    return null;
  }
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  return RouterNotifier(ref);
});

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return _ScaffoldWithNavBar(child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: EventListScreen(),
            ),
          ),
          GoRoute(
            path: '/explore',
            name: 'explore',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: EventDiscoveryScreen(
                title: 'Jelajahi Event',
                showBackButton: false,
              ),
            ),
          ),
          GoRoute(
            path: '/my-tickets',
            name: 'my-tickets',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MyTicketsScreen(),
            ),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/events/discovery',
        name: 'events-discovery',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final title = state.uri.queryParameters['title'] ?? 'Eksplorasi Event';
          final category = state.uri.queryParameters['category'];
          final city = state.uri.queryParameters['city'];
          final format = state.uri.queryParameters['format'];
          return EventDiscoveryScreen(
            title: title,
            initialCategory: category,
            initialCity: city,
            initialFormat: format,
          );
        },
      ),
      GoRoute(
        path: '/events/:id',
        name: 'event-detail',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final eventId = state.pathParameters['id'] ?? '';
          return EventDetailScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/booking/:eventId/ticket',
        name: 'booking-ticket',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final eventId = state.pathParameters['eventId'] ?? '';
          return TicketCategoryScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/booking/:eventId/form',
        name: 'booking-form',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final eventId = state.pathParameters['eventId'] ?? '';
          return BuyerFormScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/booking/:eventId/summary',
        name: 'booking-summary',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final eventId = state.pathParameters['eventId'] ?? '';
          return OrderSummaryScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/payment/:orderId/method',
        name: 'payment-method',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '';
          return PaymentMethodScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: '/payment/:orderId/success',
        name: 'payment-success',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '';
          return PaymentSuccessScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: '/my-tickets/:ticketId',
        name: 'ticket-detail',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final ticketId = state.pathParameters['ticketId'] ?? '';
          return TicketDetailScreen(ticketId: ticketId);
        },
      ),
      GoRoute(
        path: '/validator',
        name: 'validator-select',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ValidatorEventSelectScreen(),
      ),
      GoRoute(
        path: '/validator/:eventId',
        name: 'validator',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final eventId = state.pathParameters['eventId'] ?? '';
          return ValidatorScreen(eventId: eventId);
        },
      ),
    ],
  );
});

class _ScaffoldWithNavBar extends StatelessWidget {
  final Widget child;

  const _ScaffoldWithNavBar({required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/explore')) return 1;
    if (location.startsWith('/my-tickets')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/explore');
        break;
      case 2:
        context.go('/my-tickets');
        break;
      case 3:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      body: child,
      bottomNavigationBar: isDesktop
          ? null
          : Container(
              decoration: const BoxDecoration(
                color: VeriaColors.backgroundLight,
                border: Border(
                  top: BorderSide(color: VeriaColors.border, width: 1),
                ),
              ),
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) => _onItemTapped(index, context),
          backgroundColor: VeriaColors.backgroundLight,
          selectedItemColor: VeriaColors.primary,
          unselectedItemColor: VeriaColors.textSecondary,
          selectedLabelStyle: VeriaTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: VeriaColors.primary,
          ),
          unselectedLabelStyle: VeriaTextStyles.bodySmall.copyWith(
            color: VeriaColors.textSecondary,
          ),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded),
              activeIcon: Icon(Icons.search_rounded),
              label: 'Jelajahi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.confirmation_number_outlined),
              activeIcon: Icon(Icons.confirmation_number),
              label: 'Tiket Saya',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

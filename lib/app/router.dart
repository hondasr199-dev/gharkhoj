import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/admin/presentation/admin_screen.dart';
import '../features/agent/presentation/today_screen.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/chat/presentation/chat_thread_screen.dart';
import '../features/chat/presentation/chats_screen.dart';
import '../features/deals/presentation/deal_detail_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/leads/presentation/lead_detail_screen.dart';
import '../features/leads/presentation/leads_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/property/presentation/create_stub_screen.dart';
import '../features/property/presentation/property_detail_screen.dart';
import '../features/saved/presentation/saved_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/viewings/presentation/calendar_screen.dart';

/// Routes mirror the Screen Index in wireframes.md.
///
/// Auth guard: unauthenticated users are redirected to /auth; the shell
/// (bottom nav) only renders after sign-in. Detail screens (property, chat
/// thread, lead, deal, calendar, notifications, saved, admin) live OUTSIDE
/// the shell so they render full-screen on the root navigator and
/// `context.push` keeps the tab state underneath intact.
///
/// ROLE-SHAPED NAV (wireframes §3.1): one shell, five branches — branch 0/1
/// render buyer or agent screens based on the signed-in role:
///   buyer: Home | Search | [+] | Chats | Profile
///   agent: Today | Leads | [+] | Chats | Profile
final routerProvider = Provider<GoRouter>((ref) {
  // Rebuild only when the auth FLAG flips, not on every state change.
  final signedIn =
      ref.watch(authControllerProvider.select((s) => s.isAuthenticated));

  return GoRouter(
    initialLocation: signedIn ? '/home' : '/auth',
    redirect: (context, state) {
      final authed = ref.read(authControllerProvider).isAuthenticated;
      final loc = state.matchedLocation;
      if (!authed && loc != '/auth') return '/auth';
      if (authed && (loc == '/auth' || loc == '/')) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/property/:id',
        builder: (context, state) =>
            PropertyDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/chats/:id',
        builder: (context, state) =>
            ChatThreadScreen(conversationId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/agent/leads/:id',
        builder: (context, state) =>
            LeadDetailScreen(leadId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/agent/deals/:id',
        builder: (context, state) =>
            DealDetailScreen(dealId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/agent/calendar',
        builder: (context, state) => const CalendarScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/saved',
        builder: (context, state) => const SavedScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            RootShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const RoleBranch(index: 0),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/search',
              builder: (context, state) => const RoleBranch(index: 1),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/create',
              builder: (context, state) => const CreateStubScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/chats',
              builder: (context, state) => const ChatsScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ]),
        ],
      ),
    ],
  );
});

/// Branch 0/1 content depends on role (watched here so switching role in
/// Profile re-shapes the app without a restart).
class RoleBranch extends ConsumerWidget {
  const RoleBranch({required this.index, super.key});

  /// 0 = first tab (Home / Today), 1 = second tab (Search / Leads).
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(authControllerProvider).role;
    final isAgent = role == UserRole.agent;

    if (index == 0) {
      return isAgent ? const TodayScreen() : const HomeScreen();
    }
    return isAgent ? const LeadsScreen() : const SearchScreen();
  }
}

/// Bottom-nav shell — wireframes §3.1, role-shaped:
///   buyer: Home | Search | [+] | Chats | Profile
///   agent: Today | Leads | [+] | Chats | Profile
class RootShell extends ConsumerWidget {
  const RootShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(authControllerProvider).role;
    final isAgent = role == UserRole.agent;

    final destinations = isAgent
        ? const [
            NavigationDestination(
              icon: Icon(Icons.today_outlined),
              selectedIcon: Icon(Icons.today),
              label: 'Today',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Leads',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle),
              label: 'Add',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline),
              selectedIcon: Icon(Icons.chat_bubble),
              label: 'Chats',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ]
        : const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.search),
              selectedIcon: Icon(Icons.search),
              label: 'Search',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle),
              label: 'Add',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline),
              selectedIcon: Icon(Icons.chat_bubble),
              label: 'Chats',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ];

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: destinations,
      ),
    );
  }
}

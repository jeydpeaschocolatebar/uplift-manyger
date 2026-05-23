import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/applications/applications_list_screen.dart';
import 'features/applications/application_form_screen.dart';
import 'features/applications/application_detail_screen.dart';

final _router = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggedIn = authState.token != null;
      final onAuth = state.matchedLocation == '/auth';
      if (!isLoggedIn && !onAuth) return '/auth';
      if (isLoggedIn && onAuth) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/auth', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/', builder: (_, __) => const ApplicationsListScreen()),
      GoRoute(path: '/applications/new', builder: (_, __) => const ApplicationFormScreen()),
      GoRoute(
        path: '/applications/:id',
        builder: (_, state) =>
            ApplicationDetailScreen(id: int.parse(state.pathParameters['id']!)),
      ),
    ],
  );
});

class UpliftApp extends ConsumerWidget {
  const UpliftApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(_router);
    return MaterialApp.router(
      title: 'UpLift Manyger',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C63FF)),
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}

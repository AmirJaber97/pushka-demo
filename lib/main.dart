import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pushka_demo/pushka_detail_screen.dart';
import 'package:pushka_demo/pushka_list_screen.dart';

void main() {
  runApp(const ProviderScope(child: TzedakahApp()));
}

final _router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const SimulatedLoginScreen(),
    ),
    GoRoute(
      path: '/pushka',
      builder: (context, state) => const PushkaListScreen(),
    ),
    GoRoute(
      path: '/pushka/:id',
      builder: (context, state) {
        final pushkaId = state.pathParameters['id']!;
        return PushkaDetailScreen(pushkaId: pushkaId);
      },
    ),
  ],
);

class TzedakahApp extends StatelessWidget {
  const TzedakahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Tzedakah Pushka',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      routerConfig: _router,
    );
  }
}

class SimulatedLoginScreen extends StatelessWidget {
  const SimulatedLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Tzedakah Pushka",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 15,
                ),
              ),
              onPressed: () => context.go('/pushka'),
              child: const Text("Simulate Login"),
            ),
          ],
        ),
      ),
    );
  }
}

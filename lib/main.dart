import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/game/screens/game_screen.dart';
import 'features/lobby/lobby_screen.dart';

final _router = GoRouter(routes: [
  GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
  GoRoute(path: '/lobby', builder: (_, __) => const LobbyScreen()),
  GoRoute(path: '/game', builder: (_, __) => const GameScreen()),
]);

void main() => runApp(const ProviderScope(child: BaagChaalApp()));

class BaagChaalApp extends StatelessWidget {
  const BaagChaalApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'BAAG-CHAAL',
        routerConfig: _router,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF111713),
          colorScheme: const ColorScheme.dark(
              primary: Color(0xFFC79B52), surface: Color(0xFF24352A)),
        ),
      );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('बाघ चाल', style: Theme.of(context).textTheme.displayMedium),
            const Text('BAAG-CHAAL'),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () => context.push('/lobby'),
              child: const Text('Play nearby'),
            ),
            TextButton(
              onPressed: () => context.push('/game'),
              child: const Text('Play on this phone'),
            ),
          ]),
        ),
      );
}

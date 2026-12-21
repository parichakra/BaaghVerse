import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../services/link.dart';

class LobbyScreen extends ConsumerWidget {
  const LobbyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final link = ref.watch(linkProvider);
    ref.listen(linkProvider, (_, next) {
      if (next.connected) context.pushReplacement('/game');
    });
    final pending = link.pending;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !link.connected) link.leave();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Play nearby')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          FilledButton(
              onPressed: () => link.start(asHost: true),
              child: const Text('Host a game (tigers)')),
          const SizedBox(height: 8),
          FilledButton(
              onPressed: () => link.start(asHost: false),
              child: const Text('Join a game (goats)')),
          const SizedBox(height: 16),
          Text(link.message),
          for (final e in link.found.entries)
            ListTile(title: Text(e.value), onTap: () => link.join(e.key)),
          if (pending != null) ...[
            Text('Connect to ${pending.name}? '
                'Check both phones show ${pending.code}.'),
            TextButton(
                onPressed: () => link.answer(true), child: const Text('Accept')),
            TextButton(
                onPressed: () => link.answer(false), child: const Text('Decline')),
          ],
        ]),
      ),
    );
  }
}

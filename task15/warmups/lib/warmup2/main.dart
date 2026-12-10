// Warm-up 2 (20 min): a list from a fake repository that fails on demand.
// Four states in one switch; the model takes the repository through its
// constructor and never touches BuildContext or mounted.
// Run: flutter run -t lib/warmup2/main.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FakeRepo {
  FakeRepo({this.fail = false, this.empty = false});
  bool fail;
  bool empty;

  Future<List<String>> fetch() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (fail) throw Exception('no connection');
    return empty ? [] : ['Dune', 'Abai Zholy', '1984'];
  }
}

sealed class ListState {
  const ListState();
}

class Loading extends ListState {
  const Loading();
}

class Failed extends ListState {
  const Failed(this.message);
  final String message;
}

class Loaded extends ListState {
  const Loaded(this.items);
  final List<String> items;
}

class ListModel extends ChangeNotifier {
  ListModel(this._repo);
  final FakeRepo _repo;

  ListState _state = const Loading();
  ListState get state => _state;

  Future<void> load() async {
    _state = const Loading();
    notifyListeners();
    try {
      _state = Loaded(await _repo.fetch());
    } on Exception catch (e) {
      _state = Failed('$e');
    }
    notifyListeners();
  }
}

void main() {
  final repo = FakeRepo(fail: true); // flip to see each state
  runApp(
    ChangeNotifierProvider(
      create: (_) {
        final m = ListModel(repo);
        unawaited(m.load());
        return m;
      },
      child: MaterialApp(home: ListScreen(repo: repo)),
    ),
  );
}

class ListScreen extends StatelessWidget {
  const ListScreen({super.key, required this.repo});
  final FakeRepo repo;

  @override
  Widget build(BuildContext context) {
    final m = context.watch<ListModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Books')),
      body: switch (m.state) {
        Loading() => const Center(child: CircularProgressIndicator()),
        Failed(:final message) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message),
              FilledButton(
                onPressed: () {
                  repo.fail = false; // the network is back
                  unawaited(context.read<ListModel>().load());
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        Loaded(:final items) when items.isEmpty => const Center(
          child: Text('Nothing here yet.'),
        ),
        Loaded(:final items) => ListView(
          children: [for (final s in items) ListTile(title: Text(s))],
        ),
      },
    );
  }
}

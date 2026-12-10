// Warm-up 1 (20 min): the counter, with a ChangeNotifier shared by two
// screens. Provider sits ABOVE MaterialApp so every route can see it.
// Run: flutter run -t lib/warmup1/main.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Counter extends ChangeNotifier {
  int _value = 0;
  int get value => _value;

  void increment() {
    _value++;
    notifyListeners();
  }
}

void main() => runApp(
  ChangeNotifierProvider(create: (_) => Counter(), child: const CounterApp()),
);

class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(home: FirstScreen());
}

class FirstScreen extends StatelessWidget {
  const FirstScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<Counter>().value; // watch: in build
    return Scaffold(
      appBar: AppBar(title: const Text('First')),
      body: Center(child: Text('$count', style: const TextStyle(fontSize: 48))),
      floatingActionButton: FloatingActionButton(
        // read: in a callback, no rebuild subscription
        onPressed: () => context.read<Counter>().increment(),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: OutlinedButton(
          onPressed: () => unawaited(
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SecondScreen()),
            ),
          ),
          child: const Text('Open the second screen'),
        ),
      ),
    );
  }
}

class SecondScreen extends StatelessWidget {
  const SecondScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<Counter>().value;
    return Scaffold(
      appBar: AppBar(title: const Text('Second')),
      body: Center(child: Text('Same count: $count')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.read<Counter>().increment(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

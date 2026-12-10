import 'package:flutter/material.dart';

/// Nothing to show — not an error, just an empty list.
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.person_search, size: 48),
          const SizedBox(height: 8),
          Text(text),
        ],
      ),
    );
  }
}

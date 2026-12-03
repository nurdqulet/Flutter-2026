import 'package:flutter/material.dart';

/// "10 users" above the list.
class UsersHeader extends StatelessWidget {
  const UsersHeader({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        count == 1 ? '1 user' : '$count users',
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }
}

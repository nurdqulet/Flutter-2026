import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/env.dart';
import '../settings_model.dart';

/// Debug builds only: lets a tester point the app at another host.
///
/// This cannot be a --dart-define: those are fixed when the app is built,
/// and a tester changes the host on a phone that is already installed.
/// Settings shows it only behind kDebugMode, so a release never has it.
class DevHostTile extends StatelessWidget {
  const DevHostTile({super.key});

  static const _hosts = [
    Env.host,
    'jsonplaceholder.typicode.com',
    'example.invalid', // a host that does not exist: the Offline view
  ];

  Future<void> _pick(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    final messenger = ScaffoldMessenger.of(context);
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('API host'),
        children: [
          for (final h in {..._hosts})
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, h),
              child: Text(h),
            ),
        ],
      ),
    );
    if (picked == null) return; // dismissed
    await settings.setDevHost(picked == Env.host ? null : picked);
    messenger.showSnackBar(
      const SnackBar(content: Text('Restart the app to use the new host')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final host = context.select((SettingsModel s) => s.devHost) ?? Env.host;
    return ListTile(
      leading: const Icon(Icons.developer_mode),
      title: const Text('Developer: API host'),
      subtitle: Text(host),
      onTap: () => unawaited(_pick(context)),
    );
  }
}

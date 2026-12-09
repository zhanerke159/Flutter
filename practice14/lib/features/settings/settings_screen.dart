import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'about_screen.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickHost(BuildContext context, SettingsModel s) async {
    final controller = TextEditingController(text: s.devHost ?? Env.host);
    final host = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('API host'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            helperText: 'Empty = default. Restart the app to apply.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (host != null) await s.setDevHost(host);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsModel>();
    final cities = context.watch<UsersModel>().cities;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: s.dark,
            onChanged: s.setDark,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DropdownButtonFormField<String?>(
              // key: rebuild when the value changes from outside
              key: ValueKey(s.city),
              // a saved city that is not in the loaded list would crash the dropdown
              initialValue: cities.contains(s.city) ? s.city : null,
              decoration: const InputDecoration(labelText: 'City filter'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All cities'),
                ),
                for (final c in cities)
                  DropdownMenuItem<String?>(value: c, child: Text(c)),
              ],
              onChanged: s.setCity,
            ),
          ),
          // Level 3: gated, never present in a release build
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.developer_mode),
              title: const Text('Developer: API host'),
              subtitle: Text(s.devHost ?? Env.host),
              onTap: () => _pickHost(context, s),
            ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () async {
              final nav = Navigator.of(context);
              await context.read<AuthModel>().logout();
              nav.popUntil((r) => r.isFirst); // App swaps home to LoginScreen
            },
          ),
        ],
      ),
    );
  }
}

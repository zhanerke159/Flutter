import 'package:flutter/material.dart';

import '../../profile/profile_screen.dart';
import '../../settings/settings_screen.dart';
import '../new_user_screen.dart';

class UsersAppBar extends StatelessWidget implements PreferredSizeWidget {
  const UsersAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  void _open(BuildContext context, Widget screen) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => screen),
  );

  @override
  Widget build(BuildContext context) => AppBar(
    title: const Text('Users'),
    centerTitle: true,
    actions: [
      IconButton(
        icon: const Icon(Icons.person_add),
        tooltip: 'New user',
        onPressed: () => _open(context, const NewUserScreen()),
      ),
      IconButton(
        icon: const Icon(Icons.account_circle),
        tooltip: 'Profile',
        onPressed: () => _open(context, const ProfileScreen()),
      ),
      IconButton(
        icon: const Icon(Icons.settings),
        tooltip: 'Settings',
        onPressed: () => _open(context, const SettingsScreen()),
      ),
    ],
  );
}

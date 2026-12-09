import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';
import 'user_details_screen.dart';
import 'users_model.dart';
import 'widgets/city_filter_row.dart';
import 'widgets/empty_state.dart';
import 'widgets/error_view.dart';
import 'widgets/offline_banner.dart';
import 'widgets/user_tile.dart';
import 'widgets/users_app_bar.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final city = context.select<SettingsModel, String?>((s) => s.city);
    final visible = m.visible(city);
    final error = m.error;

    Widget body;
    if (m.loading && m.items.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null && m.items.isEmpty) {
      body = ErrorView(error: error, onRetry: m.load);
    } else {
      body = Column(
        children: [
          if (m.fromCache) OfflineBanner(onRetry: m.load),
          if (city != null)
            CityFilterRow(
              city: city,
              onClear: () =>
                  unawaited(context.read<SettingsModel>().setCity(null)),
            ),
          Expanded(
            child: visible.isEmpty
                ? const EmptyState()
                : RefreshIndicator(
                    onRefresh: m.load,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) => UserTile(
                        user: visible[index],
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                UserDetailsScreen(user: visible[index]),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      );
    }

    return Scaffold(appBar: const UsersAppBar(), body: body);
  }
}

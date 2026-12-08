import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import 'settings_model.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = kReleaseMode
        ? 'release'
        : kProfileMode
            ? 'profile'
            : 'debug';
    // devHost is null in release, so this is the host the app really uses
    final host = context.watch<SettingsModel>().devHost ?? Env.host;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snap) {
          final info = snap.data;
          return ListView(
            children: [
              ListTile(
                title: Text(
                  info == null
                      ? 'Loading...'
                      : 'Version ${info.version} (${info.buildNumber})',
                ),
              ),
              ListTile(title: Text('Build mode: $mode')),
              ListTile(title: Text('Env: ${Env.name}')),
              ListTile(title: Text('Host: $host')),
              ListTile(
                title: const Text('Licenses'),
                onTap: () => showLicensePage(context: context),
              ),
            ],
          );
        },
      ),
    );
  }
}
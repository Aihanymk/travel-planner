import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../auth/auth_model.dart';
import '../catalogue/widgets/region_filter_row.dart';
import 'settings_model.dart';
import 'widgets/profile_photo.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final navigator = Navigator.of(context);
    await context.read<AuthModel>().logout();
    unawaited(navigator.pushNamedAndRemoveUntil(Routes.login, (_) => false));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const ProfilePhoto(),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: settings.setDark,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DropdownButtonFormField<String?>(
              initialValue: settings.defaultRegion,
              decoration: const InputDecoration(
                labelText: 'Default region (used at start)',
              ),
              items: [
                const DropdownMenuItem<String?>(child: Text('All regions')),
                for (final r in RegionFilterRow.regions)
                  DropdownMenuItem<String?>(value: r, child: Text(r)),
              ],
              onChanged: settings.setDefaultRegion,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).pushNamed(Routes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}

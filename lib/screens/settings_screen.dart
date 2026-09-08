import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../services/user_service.dart';
import '../widgets/custom_dialogs.dart';
import 'signin_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> logout(
    BuildContext context,
  ) async {
    final confirmed =
        await CustomDialogs
            .showConfirmation(
      context: context,
      title: 'Sign Out',
      message:
          'Are you sure you want to sign out?',
    );

    if (!confirmed) return;

    await UserService().logout();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const SignInScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider =
        context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              20,
              16,
              8,
            ),
            child: Text(
              'Preferences',
              style: TextStyle(
                fontSize: 18,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),

          SwitchListTile(
            secondary:
                const Icon(Icons.dark_mode),
            title:
                const Text('Dark Mode'),
            subtitle: const Text(
              'Use dark appearance',
            ),
            value:
                themeProvider.isDarkMode,
            onChanged: (value) {
              themeProvider
                  .setDarkMode(value);
            },
          ),

          const Divider(),

          ListTile(
            leading: const Icon(
              Icons.logout,
              color: Colors.red,
            ),
            title: const Text(
              'Sign Out',
              style: TextStyle(
                color: Colors.red,
              ),
            ),
            onTap: () => logout(context),
          ),
        ],
      ),
    );
  }
}
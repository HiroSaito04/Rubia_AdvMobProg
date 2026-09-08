import 'package:flutter/material.dart';

import '../widgets/facebook_logo.dart';
import 'newsfeed_screen.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    NewsfeedScreen(),
    NotificationScreen(),
    ProfileScreen(),
  ];

  void _changeTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SettingsScreen(),
      ),
    );
  }

  Widget _buildTitle() {
    switch (_currentIndex) {
      case 0:
        return const FacebookLogo(
          iconSize: 29,
          textSize: 28,
        );

      case 1:
        return const Text(
          'Notifications',
          style: TextStyle(
            fontFamily: 'Frutiger',
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        );

      case 2:
        return const Text(
          'Profile',
          style: TextStyle(
            fontFamily: 'Frutiger',
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        );

      default:
        return const Text('Facebook');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: _buildTitle(),
        elevation: 0,
        scrolledUnderElevation: 1,
        actions: [
          // Search-style Facebook button.
          if (_currentIndex == 0)
            Padding(
              padding:
                  const EdgeInsets.only(right: 4),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  tooltip: 'Search',
                  icon: const Icon(
                    Icons.search,
                    size: 21,
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Search is not required for this exam.',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

          Padding(
            padding:
                const EdgeInsets.only(right: 8),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest,
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: 'Settings',
                icon: const Icon(
                  Icons.settings_outlined,
                  size: 20,
                ),
                onPressed: _openSettings,
              ),
            ),
          ),
        ],
      ),

      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _changeTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(
              Icons.home_outlined,
            ),
            selectedIcon: Icon(
              Icons.home,
              color: Color(0xFF1877F2),
            ),
            label: 'Home',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.notifications_outlined,
            ),
            selectedIcon: Icon(
              Icons.notifications,
              color: Color(0xFF1877F2),
            ),
            label: 'Notifications',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.person_outline,
            ),
            selectedIcon: Icon(
              Icons.person,
              color: Color(0xFF1877F2),
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
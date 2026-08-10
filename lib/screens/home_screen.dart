import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../widgets/custom_text.dart';
import 'article_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final String username;

  const HomeScreen({
    super.key,
    this.username = '',
  });

  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final PageController _pageController =
      PageController();

  final List<String> _titles = const [
    'Articles',
    'Notifications',
    'Profile',
    'Settings',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _tappedBar(int value) {
    setState(() {
      _selectedIndex = value;
    });

    _pageController.jumpToPage(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 2,
        title: CustomText(
          text: _titles[_selectedIndex],
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
        ),
      ),

      body: PageView(
        controller: _pageController,
        onPageChanged: (page) {
          setState(() {
            _selectedIndex = page;
          });
        },
        children: [    
          const ArticleScreen(),

          Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons
                        .notifications_none_outlined,
                    size: 60.sp,
                  ),
                  SizedBox(height: 12.h),
                  CustomText(
                    text:
                        'No notifications yet.',
                    fontSize: 15.sp,
                    textAlign:
                        TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          ProfileScreen(
            username: widget.username,
          ),

          const SettingsScreen(),
        ],
      ),

      bottomNavigationBar:
          BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _tappedBar,

        type: BottomNavigationBarType.fixed,

        items: const [
          BottomNavigationBarItem(
            icon:
                Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),

          BottomNavigationBarItem(
            icon: Icon(
              Icons.notifications_outlined,
            ),
            activeIcon: Icon(
              Icons.notifications,
            ),
            label: 'Notifications',
          ),

          BottomNavigationBarItem(
            icon:
                Icon(Icons.person_outline),
            activeIcon:
                Icon(Icons.person),
            label: 'Profile',
          ),

          BottomNavigationBarItem(
            icon:
                Icon(Icons.settings_outlined),
            activeIcon:
                Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
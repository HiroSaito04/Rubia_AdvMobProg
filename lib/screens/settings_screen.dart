//lib\screens\settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../widgets/custom_text.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeModel =
        context.watch<ThemeProvider>();

    return SafeArea(
      child: ListView(
        padding: EdgeInsets.all(20.w),
        children: [
          CustomText(
            text: 'Appearance',
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
          ),

          SizedBox(height: 12.h),

          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(14.r),
            ),
            child: SwitchListTile(
              contentPadding:
                  EdgeInsets.symmetric(
                horizontal: 18.w,
                vertical: 8.h,
              ),
              secondary: Icon(
                themeModel.isDark
                    ? Icons.dark_mode
                    : Icons.light_mode,
                size: 28.sp,
              ),
              title: CustomText(
                text: 'Dark Mode',
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
              subtitle: CustomText(
                text: themeModel.isDark
                    ? 'Dark theme is currently enabled.'
                    : 'Light theme is currently enabled.',
                fontSize: 12.sp,
              ),
              value: themeModel.isDark,
              onChanged: (_) {
                themeModel.toggleTheme();
              },
            ),
          ),

          SizedBox(height: 20.h),

          CustomText(
            text: 'About',
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
          ),

          SizedBox(height: 12.h),

          Card(
            child: ListTile(
              leading:
                  const Icon(Icons.info_outline),
              title: const Text('Advance Mobile Programming App'),
              subtitle:
                  const Text('Version 1.0.0 | Lab Act 02'),
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../widgets/custom_text.dart';

class ProfileScreen extends StatelessWidget {
  final String username;

  const ProfileScreen({
    super.key,
    this.username = '',
  });

  @override
  Widget build(BuildContext context) {
    final displayName =
        username.trim().isEmpty
            ? 'Blog User'
            : username;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            SizedBox(height: 20.h),

            CircleAvatar(
              radius: 48.r,
              child: Icon(
                Icons.person,
                size: 54.sp,
              ),
            ),

            SizedBox(height: 14.h),

            CustomText(
              text: displayName,
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 6.h),

            CustomText(
              text: 'Blog App Profile',
              fontSize: 13.sp,
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 28.h),

            Card(
              child: Column(
                children: const [
                  ListTile(
                    leading: Icon(
                      Icons.article_outlined,
                    ),
                    title:
                        Text('My Articles'),
                    trailing: Icon(
                      Icons.chevron_right,
                    ),
                  ),
                  Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.favorite_border,
                    ),
                    title:
                        Text('Liked Articles'),
                    trailing: Icon(
                      Icons.chevron_right,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
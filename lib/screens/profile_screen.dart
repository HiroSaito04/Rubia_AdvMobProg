import 'package:flutter/material.dart';

import '../models/post.dart';
import '../models/user.dart';
import '../services/post_service.dart';
import '../services/user_service.dart';
import '../widgets/custom_info.dart';
import '../widgets/post_card.dart';
import '../widgets/user_avatar.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();
  final PostService _postService = PostService();

  UserModel? user;
  List<Post> posts = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // Get the currently logged-in user from SharedPreferences.
      final savedUser = await _userService.getSavedUser();

      if (savedUser == null) {
        if (!mounted) return;

        setState(() {
          user = null;
          posts = [];
          isLoading = false;
          errorMessage = 'No logged-in user found.';
        });

        return;
      }

      // Enhancement 2:
      // Get posts using the logged-in user's user ID.
      final userPosts = await _postService.getPostsByUser(
        savedUser.id,
      );

      if (!mounted) return;

      setState(() {
        user = savedUser;
        posts = userPosts;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SettingsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (user == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.person_off_outlined,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              Text(
                errorMessage ?? 'User not found.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadProfile,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadProfile,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          // Cover photo placeholder.
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                width: double.infinity,
                height: 180,
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                ),
                child: const Icon(
                  Icons.landscape_outlined,
                  size: 70,
                  color: Colors.grey,
                ),
              ),

              Positioned(
                bottom: -55,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context)
                        .scaffoldBackgroundColor,
                  ),
                  child: UserAvatar(
                    userId: user!.id,
                    imageUrl: user!.image,
                    radius: 55,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 65),

          // User name.
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
              ),
              child: Text(
                user!.fullName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Frutiger',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 4),

          Center(
            child: Text(
              '@${user!.username}',
              style: TextStyle(
                fontFamily: 'Frutiger',
                fontSize: 14,
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Profile action.
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _openSettings,
                    icon: const Icon(Icons.settings),
                    label: const Text('Settings'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xFF1877F2),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // User information.
          CustomInfo(
            icon: Icons.email_outlined,
            title: 'Email',
            value: user!.email,
          ),

          CustomInfo(
            icon: Icons.person_outline,
            title: 'Username',
            value: user!.username,
          ),

          CustomInfo(
            icon: Icons.badge_outlined,
            title: 'Gender',
            value: user!.gender.isEmpty
                ? 'Not available'
                : user!.gender,
          ),

          const SizedBox(height: 8),

          Container(
            height: 8,
            color: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest,
          ),

          // Posts section.
          Padding(
            padding: const EdgeInsets.fromLTRB(
              16,
              18,
              16,
              8,
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Posts',
                    style: TextStyle(
                      fontFamily: 'Frutiger',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '${posts.length}',
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          if (errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                errorMessage!,
                style: const TextStyle(
                  color: Colors.red,
                ),
              ),
            ),

          if (posts.isEmpty && errorMessage == null)
            const Padding(
              padding: EdgeInsets.symmetric(
                vertical: 40,
                horizontal: 16,
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.article_outlined,
                    size: 55,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No posts available.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

          ...posts.map(
            (post) => PostCard(
              post: post,
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
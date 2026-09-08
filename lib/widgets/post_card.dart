import 'package:flutter/material.dart';

import '../models/post.dart';
import '../models/user.dart';
import '../screens/detail_screen.dart';
import '../services/notification_service.dart';
import '../services/reaction_service.dart';
import '../services/user_service.dart';
import 'user_avatar.dart';

class PostCard extends StatefulWidget {
  final Post post;
  final VoidCallback? onCommentTap;

  const PostCard({
    super.key,
    required this.post,
    this.onCommentTap,
  });

  @override
  State<PostCard> createState() =>
      _PostCardState();
}

class _PostCardState extends State<PostCard> {
  final UserService _userService =
      UserService();

  final ReactionService _reactionService =
      ReactionService();

  final NotificationService
      _notificationService =
      NotificationService();

  UserModel? author;
  UserModel? currentUser;

  bool liked = false;
  bool changingLike = false;

  int get displayedLikes {
    return widget.post.likes +
        (liked ? 1 : 0);
  }

  @override
  void initState() {
    super.initState();

    _loadPostInformation();
  }

  @override
  void didUpdateWidget(
    covariant PostCard oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.post.id !=
            widget.post.id ||
        oldWidget.post.userId !=
            widget.post.userId) {
      _loadPostInformation();
    }
  }

  Future<void> _loadPostInformation() async {
    UserModel? loadedAuthor;
    UserModel? loggedUser;
    bool savedLike = false;

    try {
      loadedAuthor =
          await _userService.getUserById(
        widget.post.userId,
      );
    } catch (_) {}

    loggedUser =
        await _userService.getSavedUser();

    if (loggedUser != null) {
      savedLike =
          await _reactionService.isLiked(
        userId: loggedUser.id,
        postId: widget.post.id,
      );
    }

    if (!mounted) return;

    setState(() {
      author = loadedAuthor;
      currentUser = loggedUser;
      liked = savedLike;
    });
  }

  Future<void> _toggleLike() async {
    if (changingLike ||
        currentUser == null) {
      return;
    }

    setState(() {
      changingLike = true;
    });

    try {
      final newValue =
          await _reactionService.toggleLike(
        userId: currentUser!.id,
        postId: widget.post.id,
      );

      if (!mounted) return;

      setState(() {
        liked = newValue;
      });

      if (newValue) {
        final name = author?.fullName ??
            'User ${widget.post.userId}';

        await _notificationService
            .addNotification(
          type: 'like',
          message:
              'You liked $name\'s post.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          changingLike = false;
        });
      }
    }
  }

  void _openComments() {
    if (widget.onCommentTap != null) {
      widget.onCommentTap!();
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          post: widget.post,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authorName =
        author?.fullName ??
            'User ${widget.post.userId}';

    final username =
        author?.username ?? '';

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding:
            const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                UserAvatar(
                  userId:
                      widget.post.userId,
                  radius: 22,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      Text(
                        authorName,
                        style:
                            const TextStyle(
                          fontFamily:
                              'Frutiger',
                          fontWeight:
                              FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      if (username
                          .isNotEmpty)
                        Text(
                          '@$username',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(
                              context,
                            )
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),

                const Icon(
                  Icons.more_horiz,
                ),
              ],
            ),

            const SizedBox(height: 14),

            Text(
              widget.post.body,
              style: const TextStyle(
                fontFamily: 'Frutiger',
                fontSize: 15,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.all(
                    4,
                  ),
                  decoration:
                      const BoxDecoration(
                    color:
                        Color(0xFF1877F2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.thumb_up,
                    size: 11,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(width: 6),

                Text(
                  '$displayedLikes',
                ),

                const Spacer(),

                TextButton(
                  onPressed: _openComments,
                  child: const Text(
                    'Comments',
                  ),
                ),
              ],
            ),

            const Divider(height: 1),

            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: changingLike
                        ? null
                        : _toggleLike,
                    icon: Icon(
                      liked
                          ? Icons.thumb_up
                          : Icons
                              .thumb_up_alt_outlined,
                      color: liked
                          ? const Color(
                              0xFF1877F2,
                            )
                          : null,
                    ),
                    label: Text(
                      'Like',
                      style: TextStyle(
                        fontWeight: liked
                            ? FontWeight.bold
                            : FontWeight
                                .normal,
                        color: liked
                            ? const Color(
                                0xFF1877F2,
                              )
                            : null,
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: TextButton.icon(
                    onPressed:
                        _openComments,
                    icon: const Icon(
                      Icons
                          .mode_comment_outlined,
                    ),
                    label: const Text(
                      'Comment',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
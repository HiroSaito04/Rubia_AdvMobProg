import 'package:flutter/material.dart';

import '../models/comment.dart';
import '../models/post.dart';
import '../models/user.dart';
import '../services/comment_service.dart';
import '../services/notification_service.dart';
import '../services/user_service.dart';
import '../widgets/post_card.dart';
import '../widgets/user_avatar.dart';

class DetailScreen extends StatefulWidget {
  final Post post;

  const DetailScreen({
    super.key,
    required this.post,
  });

  @override
  State<DetailScreen> createState() =>
      _DetailScreenState();
}

class _DetailScreenState
    extends State<DetailScreen> {
  final CommentService _commentService =
      CommentService();

  final UserService _userService =
      UserService();

  final NotificationService
      _notificationService =
      NotificationService();

  final TextEditingController
      commentController =
      TextEditingController();

  final FocusNode commentFocus =
      FocusNode();

  List<Comment> comments = [];

  UserModel? currentUser;

  bool isLoading = true;
  bool isAdding = false;

  @override
  void initState() {
    super.initState();

    _loadData();
  }

  @override
  void dispose() {
    commentController.dispose();
    commentFocus.dispose();

    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final user =
          await _userService.getSavedUser();

      final loadedComments =
          await _commentService
              .getCommentsByPost(
        widget.post.id,
      );

      if (!mounted) return;

      setState(() {
        currentUser = user;
        comments = loadedComments;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Unable to load comments: $e',
          ),
        ),
      );
    }
  }

  Future<void> _addComment() async {
    final text =
        commentController.text.trim();

    if (text.isEmpty ||
        currentUser == null ||
        isAdding) {
      return;
    }

    setState(() {
      isAdding = true;
    });

    try {
      final newComment =
          await _commentService.addComment(
        body: text,
        postId: widget.post.id,
        userId: currentUser!.id,
      );

      if (!mounted) return;

      setState(() {
        comments.insert(
          0,
          newComment,
        );

        commentController.clear();
      });

      await _notificationService
          .addNotification(
        type: 'comment',
        message:
            'You commented on User '
            '${widget.post.userId}\'s post.',
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Failed to add comment: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isAdding = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Post Details'),
      ),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? const Center(
                    child:
                        CircularProgressIndicator(),
                  )
                : RefreshIndicator(
                    onRefresh: _loadData,
                    child: ListView(
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      children: [
                        PostCard(
                          post:
                              widget.post,
                          onCommentTap: () {
                            commentFocus
                                .requestFocus();
                          },
                        ),

                        Padding(
                          padding:
                              const EdgeInsets
                                  .fromLTRB(
                            16,
                            12,
                            16,
                            8,
                          ),
                          child: Text(
                            'Comments '
                            '(${comments.length})',
                            style:
                                const TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ),

                        if (comments
                            .isEmpty)
                          const Padding(
                            padding:
                                EdgeInsets
                                    .all(
                              30,
                            ),
                            child: Center(
                              child: Text(
                                'No comments yet.',
                              ),
                            ),
                          ),

                        ...comments.map(
                          (comment) =>
                              _buildComment(
                            comment,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),

          _buildCommentBox(),
        ],
      ),
    );
  }

  Widget _buildComment(
    Comment comment,
  ) {
    final name =
        comment.user.fullName.isNotEmpty
            ? comment.user.fullName
            : comment.user.username;

    return Padding(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          UserAvatar(
            userId: comment.user.id,
            radius: 20,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Container(
              padding:
                  const EdgeInsets.all(
                12,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest,
                borderRadius:
                    BorderRadius.circular(
                  16,
                ),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Text(
                    name,
                    style:
                        const TextStyle(
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(comment.body),

                  if (comment.likes > 0)
                    Padding(
                      padding:
                          const EdgeInsets
                              .only(
                        top: 6,
                      ),
                      child: Text(
                        '${comment.likes} likes',
                        style: Theme.of(
                          context,
                        )
                            .textTheme
                            .bodySmall,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentBox() {
    return SafeArea(
      top: false,
      child: Container(
        padding:
            const EdgeInsets.fromLTRB(
          10,
          8,
          10,
          8,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .surface,
          boxShadow: const [
            BoxShadow(
              blurRadius: 4,
              offset: Offset(0, -1),
              color: Color(0x22000000),
            ),
          ],
        ),
        child: Row(
          children: [
            if (currentUser != null)
              UserAvatar(
                userId: currentUser!.id,
                imageUrl:
                    currentUser!.image,
                radius: 20,
              )
            else
              const CircleAvatar(
                radius: 20,
                child:
                    Icon(Icons.person),
              ),

            const SizedBox(width: 8),

            Expanded(
              child: TextField(
                controller:
                    commentController,
                focusNode: commentFocus,
                minLines: 1,
                maxLines: 4,
                textInputAction:
                    TextInputAction.send,
                onSubmitted: (_) {
                  _addComment();
                },
                decoration:
                    InputDecoration(
                  hintText:
                      'Write a comment...',
                  filled: true,
                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      24,
                    ),
                    borderSide:
                        BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets
                          .symmetric(
                    horizontal: 15,
                    vertical: 10,
                  ),
                ),
              ),
            ),

            IconButton(
              onPressed:
                  isAdding
                      ? null
                      : _addComment,
              icon: isAdding
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.send,
                      color: Color(
                        0xFF1877F2,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
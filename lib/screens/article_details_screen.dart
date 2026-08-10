//lib\screens\article_details_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/article_model.dart';
import '../models/comment_model.dart';
import '../services/article_service.dart';
import '../widgets/custom_text.dart';

class ArticleDetailsScreen extends StatefulWidget {
  final Article article;
  final bool initiallyLiked;
  final ValueChanged<bool>? onLikeChanged;

  const ArticleDetailsScreen({
    super.key,
    required this.article,
    this.initiallyLiked = false,
    this.onLikeChanged,
  });

  @override
  State<ArticleDetailsScreen> createState() =>
      _ArticleDetailsScreenState();
}

class _ArticleDetailsScreenState
    extends State<ArticleDetailsScreen> {
  late Future<List<Comment>> _futureComments;

  final GlobalKey _commentsKey = GlobalKey();

  late bool _isLiked;

  @override
  void initState() {
    super.initState();

    _isLiked = widget.initiallyLiked;
    _futureComments = _getComments();
  }

  Future<List<Comment>> _getComments() async {
    final response = await ArticleService()
        .getCommentsByArticle(widget.article.id);

    return response
        .map<Comment>(
          (item) => Comment.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
    });

    widget.onLikeChanged?.call(_isLiked);
  }

  void _scrollToComments() {
    final commentContext =
        _commentsKey.currentContext;

    if (commentContext != null) {
      Scrollable.ensureVisible(
        commentContext,
        duration:
            const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        title: CustomText(
          text: 'Article Details',
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24.r,
                  child: Text(
                    widget.article.userId.toString(),
                  ),
                ),
                SizedBox(width: 12.w),
                Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text:
                          'User ${widget.article.userId}',
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    SizedBox(height: 3.h),
                    CustomText(
                      text:
                          'Article #${widget.article.id}',
                      fontSize: 12.sp,
                    ),
                  ],
                ),
              ],
            ),

            SizedBox(height: 18.h),

            ClipRRect(
              borderRadius:
                  BorderRadius.circular(14.r),
              child: SizedBox(
                height: 220.h,
                width: double.infinity,
                child: const Placeholder(),
              ),
            ),

            SizedBox(height: 22.h),

            CustomText(
              text: widget.article.title,
              fontSize: 26.sp,
              fontWeight: FontWeight.w700,
            ),

            SizedBox(height: 16.h),

            CustomText(
              text: widget.article.body,
              fontSize: 15.sp,
              letterSpacing: 0.2,
            ),

            SizedBox(height: 20.h),

            const Divider(),

            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(8.r),
                    onTap: _toggleLike,
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(
                        vertical: 12.h,
                      ),
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isLiked
                                ? Icons.favorite
                                : Icons
                                    .favorite_border,
                            color: _isLiked
                                ? Colors.red
                                : null,
                          ),
                          SizedBox(width: 7.w),
                          CustomText(
                            text: _isLiked
                                ? 'Liked'
                                : 'Like',
                            fontSize: 14.sp,
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(
                  height: 32.h,
                  child:
                      const VerticalDivider(),
                ),

                Expanded(
                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(8.r),
                    onTap: _scrollToComments,
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(
                        vertical: 12.h,
                      ),
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons
                                .chat_bubble_outline,
                          ),
                          SizedBox(width: 7.w),
                          CustomText(
                            text: 'Comments',
                            fontSize: 14.sp,
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const Divider(),

            SizedBox(height: 24.h),

            Container(
              key: _commentsKey,
              child: CustomText(
                text: 'Comments',
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
              ),
            ),

            SizedBox(height: 14.h),

            FutureBuilder<List<Comment>>(
              future: _futureComments,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 30.h,
                    ),
                    child: const Center(
                      child:
                          CircularProgressIndicator
                              .adaptive(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.w),
                      child: CustomText(
                        text:
                            'Unable to load comments.',
                        fontSize: 13.sp,
                      ),
                    ),
                  );
                }

                final comments =
                    snapshot.data ?? [];

                if (comments.isEmpty) {
                  return CustomText(
                    text:
                        'No comments available.',
                    fontSize: 13.sp,
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics:
                      const NeverScrollableScrollPhysics(),
                  itemCount: comments.length,
                  separatorBuilder: (_, __) =>
                      const Divider(),
                  itemBuilder: (context, index) {
                    final comment =
                        comments[index];

                    final avatarLetter =
                        comment.name.isNotEmpty
                            ? comment.name[0]
                                .toUpperCase()
                            : '?';

                    return Padding(
                      padding:
                          EdgeInsets.symmetric(
                        vertical: 8.h,
                      ),
                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 20.r,
                            child: Text(
                              avatarLetter,
                            ),
                          ),

                          SizedBox(width: 12.w),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                              children: [
                                CustomText(
                                  text:
                                      comment.name,
                                  fontSize: 13.sp,
                                  fontWeight:
                                      FontWeight.w700,
                                ),

                                SizedBox(
                                  height: 2.h,
                                ),

                                CustomText(
                                  text:
                                      comment.email,
                                  fontSize: 11.sp,
                                ),

                                SizedBox(
                                  height: 7.h,
                                ),

                                CustomText(
                                  text:
                                      comment.body,
                                  fontSize: 13.sp,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
//lib\widgets\article_card.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/article_model.dart';
import 'custom_text.dart';

class ArticleCard extends StatelessWidget {
  final Article article;
  final bool isLiked;
  final VoidCallback onTap;
  final VoidCallback onLike;
  final VoidCallback onComment;

  const ArticleCard({
    super.key,
    required this.article,
    required this.isLiked,
    required this.onTap,
    required this.onLike,
    required this.onComment,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20.r,
                    child: Text(
                      article.userId.toString(),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: 'User ${article.userId}',
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                        SizedBox(height: 2.h),
                        CustomText(
                          text: 'Article #${article.id}',
                          fontSize: 11.sp,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.more_horiz,
                    size: 22.sp,
                  ),
                ],
              ),

              SizedBox(height: 14.h),

              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: SizedBox(
                  width: double.infinity,
                  height: 160.h,
                  child: const Placeholder(),
                ),
              ),

              SizedBox(height: 14.h),

              CustomText(
                text: article.title,
                fontSize: 19.sp,
                fontWeight: FontWeight.w700,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              SizedBox(height: 8.h),

              CustomText(
                text: article.body,
                fontSize: 13.sp,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),

              SizedBox(height: 12.h),

              const Divider(),

              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8.r),
                      onTap: onLike,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 8.h,
                        ),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Icon(
                              isLiked
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 21.sp,
                              color: isLiked
                                  ? Colors.red
                                  : null,
                            ),
                            SizedBox(width: 6.w),
                            CustomText(
                              text: isLiked ? 'Liked' : 'Like',
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(
                    height: 28.h,
                    child: const VerticalDivider(),
                  ),

                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8.r),
                      onTap: onComment,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 8.h,
                        ),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline,
                              size: 20.sp,
                            ),
                            SizedBox(width: 6.w),
                            CustomText(
                              text: 'Comment',
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
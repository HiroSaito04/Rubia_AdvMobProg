import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/article_model.dart';
import '../services/article_service.dart';
import '../widgets/article_card.dart';
import '../widgets/custom_text.dart';
import 'article_details_screen.dart';

class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key});

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  late Future<List<Article>> _futureArticles;

  final TextEditingController _searchController =
      TextEditingController();

  final Set<int> _likedArticles = {};

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _futureArticles = _getAllArticles();
  }

  Future<List<Article>> _getAllArticles() async {
    final response = await ArticleService().getAllArticle();

    return response
        .map<Article>(
          (item) => Article.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  void _openArticleDetails(Article article) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ArticleDetailsScreen(
          article: article,
          initiallyLiked: _likedArticles.contains(article.id),
          onLikeChanged: (liked) {
            setState(() {
              if (liked) {
                _likedArticles.add(article.id);
              } else {
                _likedArticles.remove(article.id);
              }
            });
          },
        ),
      ),
    );
  }

  void _toggleLike(int articleId) {
    setState(() {
      if (_likedArticles.contains(articleId)) {
        _likedArticles.remove(articleId);
      } else {
        _likedArticles.add(articleId);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              20.w,
              18.h,
              20.w,
              10.h,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery =
                      value.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search articles...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();

                          setState(() {
                            _searchQuery = '';
                          });
                        },
                        icon: const Icon(Icons.close),
                      )
                    : null,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(14.r),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(14.r),
                  borderSide: BorderSide(
                    color: Theme.of(context)
                        .dividerColor,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(14.r),
                  borderSide: BorderSide(
                    width: 2,
                    color: Theme.of(context)
                        .colorScheme
                        .primary,
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            child: FutureBuilder<List<Article>>(
              future: _futureArticles,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return Center(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator
                            .adaptive(),
                        SizedBox(height: 12.h),
                        CustomText(
                          text: 'Loading articles...',
                          fontSize: 14.sp,
                        ),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.w),
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48.sp,
                          ),
                          SizedBox(height: 12.h),
                          CustomText(
                            text:
                                'Unable to load articles.',
                            fontSize: 15.sp,
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 12.h),
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                _futureArticles =
                                    _getAllArticles();
                              });
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final allArticles =
                    snapshot.data ?? [];

                final filteredArticles =
                    allArticles.where((article) {
                  if (_searchQuery.isEmpty) {
                    return true;
                  }

                  return article.title
                          .toLowerCase()
                          .contains(_searchQuery) ||
                      article.body
                          .toLowerCase()
                          .contains(_searchQuery);
                }).toList();

                if (filteredArticles.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 48.sp,
                        ),
                        SizedBox(height: 10.h),
                        CustomText(
                          text: 'No articles found.',
                          fontSize: 15.sp,
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    final refreshedArticles =
                        _getAllArticles();

                    setState(() {
                      _futureArticles =
                          refreshedArticles;
                    });

                    await refreshedArticles;
                  },
                  child: ListView.separated(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      20.w,
                      8.h,
                      20.w,
                      20.h,
                    ),
                    itemCount:
                        filteredArticles.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(height: 14.h),
                    itemBuilder: (context, index) {
                      final article =
                          filteredArticles[index];

                      return ArticleCard(
                        article: article,
                        isLiked: _likedArticles
                            .contains(article.id),
                        onLike: () =>
                            _toggleLike(article.id),

                        onTap: () =>
                            _openArticleDetails(
                              article,
                            ),

                        onComment: () =>
                            _openArticleDetails(
                              article,
                            ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
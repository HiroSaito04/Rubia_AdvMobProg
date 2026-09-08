import 'package:flutter/material.dart';

import '../models/post.dart';
import '../services/post_service.dart';
import '../widgets/post_card.dart';

class NewsfeedScreen extends StatefulWidget {
  const NewsfeedScreen({super.key});

  @override
  State<NewsfeedScreen> createState() =>
      _NewsfeedScreenState();
}

class _NewsfeedScreenState
    extends State<NewsfeedScreen> {
  final PostService _postService =
      PostService();

  late Future<List<Post>> postsFuture;

  @override
  void initState() {
    super.initState();

    loadPosts();
  }

  void loadPosts() {
    postsFuture =
        _postService.getPosts(limit: 30);
  }

  Future<void> refreshPosts() async {
    setState(() {
      loadPosts();
    });

    await postsFuture;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Post>>(
      future: postsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child:
                CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 50,
                ),
                const SizedBox(height: 10),
                Text(
                  'Unable to load posts.\n'
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      loadPosts();
                    });
                  },
                  child:
                      const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final posts =
            snapshot.data ?? [];

        if (posts.isEmpty) {
          return const Center(
            child: Text('No posts found.'),
          );
        }

        return RefreshIndicator(
          onRefresh: refreshPosts,
          child: ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              return PostCard(
                post: posts[index],
              );
            },
          ),
        );
      },
    );
  }
}
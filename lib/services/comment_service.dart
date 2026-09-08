import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants.dart';
import '../models/comment.dart';

class CommentService {
  String _localCommentKey(int postId) {
    return 'local_comments_post_$postId';
  }

  Future<List<Comment>> getCommentsByPost(
    int postId,
  ) async {
    final localComments =
        await getLocalComments(postId);

    try {
      final uri =
          Uri.parse('$host/comments/post/$postId');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data =
            jsonDecode(response.body);

        final List commentsJson =
            data['comments'] ?? [];

        final apiComments = commentsJson
            .map(
              (item) => Comment.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList();

        // Avoid duplicates in case an ID appears in both.
        final localIds =
            localComments.map((e) => e.id).toSet();

        final filteredApiComments = apiComments
            .where(
              (comment) =>
                  !localIds.contains(comment.id),
            )
            .toList();

        return [
          ...localComments,
          ...filteredApiComments,
        ];
      }

      if (localComments.isNotEmpty) {
        return localComments;
      }

      throw Exception(
        'Failed to load comments: '
        '${response.statusCode}',
      );
    } catch (_) {
      if (localComments.isNotEmpty) {
        return localComments;
      }

      rethrow;
    }
  }

  Future<Comment> addComment({
    required String body,
    required int postId,
    required int userId,
  }) async {
    final uri = Uri.parse('$host/comments/add');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'body': body,
        'postId': postId,
        'userId': userId,
      }),
    );

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      final comment = Comment.fromJson(
        jsonDecode(response.body),
      );

      // DummyJSON simulates the POST.
      // Save it ourselves so it remains in the app.
      await _saveLocalComment(comment);

      return comment;
    }

    throw Exception(
      'Failed to add comment: '
      '${response.statusCode}',
    );
  }

  Future<void> _saveLocalComment(
    Comment comment,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final key =
        _localCommentKey(comment.postId);

    final saved =
        prefs.getStringList(key) ?? [];

    saved.insert(
      0,
      jsonEncode(comment.toJson()),
    );

    await prefs.setStringList(
      key,
      saved,
    );
  }

  Future<List<Comment>> getLocalComments(
    int postId,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final saved = prefs.getStringList(
          _localCommentKey(postId),
        ) ??
        [];

    final comments = <Comment>[];

    for (final item in saved) {
      try {
        comments.add(
          Comment.fromJson(
            jsonDecode(item),
          ),
        );
      } catch (_) {
        // Ignore corrupted local entries.
      }
    }

    return comments;
  }
}
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants.dart';

class ArticleService {
  Future<List<dynamic>> getAllArticle() async {
    final response = await http
        .get(
          Uri.parse('$host/posts'),
        )
        .timeout(
          const Duration(seconds: 10),
        );

    if (response.statusCode == 200) {
      final decodedData = jsonDecode(response.body);

      if (decodedData is List) {
        return decodedData;
      }

      throw Exception('Invalid article response.');
    }

    throw Exception(
      'Failed to load articles. Status: ${response.statusCode}',
    );
  }

  Future<List<dynamic>> getCommentsByArticle(int articleId) async {
    final response = await http
        .get(
          Uri.parse('$host/comments?postId=$articleId'),
        )
        .timeout(
          const Duration(seconds: 10),
        );

    if (response.statusCode == 200) {
      final decodedData = jsonDecode(response.body);

      if (decodedData is List) {
        return decodedData;
      }

      throw Exception('Invalid comment response.');
    }

    throw Exception(
      'Failed to load comments. Status: ${response.statusCode}',
    );
  }
}
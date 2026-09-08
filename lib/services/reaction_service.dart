import 'package:shared_preferences/shared_preferences.dart';

class ReactionService {
  String _likedKey({
    required int userId,
    required int postId,
  }) {
    return 'liked_${userId}_$postId';
  }

  Future<bool> isLiked({
    required int userId,
    required int postId,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(
          _likedKey(
            userId: userId,
            postId: postId,
          ),
        ) ??
        false;
  }

  Future<bool> toggleLike({
    required int userId,
    required int postId,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final key = _likedKey(
      userId: userId,
      postId: postId,
    );

    final oldValue = prefs.getBool(key) ?? false;
    final newValue = !oldValue;

    await prefs.setBool(key, newValue);

    return newValue;
  }
}
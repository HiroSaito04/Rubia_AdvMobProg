import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants.dart';
import '../models/user.dart';

class UserService {
  static const String _userKey = 'logged_in_user';

  /// Keeps already loaded users in memory so that every post
  /// does not repeatedly request the same profile.
  static final Map<int, UserModel> _userCache = {};

  /// Login using DummyJSON authentication.
  Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    final Uri uri = Uri.parse(
      '$host/auth/login',
    );

    final http.Response response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': username,
        'password': password,
        'expiresInMins': 60,
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data =
          jsonDecode(response.body);

      final UserModel user =
          UserModel.fromJson(data);

      /// Add logged-in user to memory cache.
      _userCache[user.id] = user;

      /// Save the authenticated user.
      await saveUser(user);

      return user;
    }

    String errorMessage = 'Login failed.';

    try {
      final Map<String, dynamic> data =
          jsonDecode(response.body);

      if (data['message'] != null) {
        errorMessage =
            data['message'].toString();
      }
    } catch (_) {
      // Keep default error message.
    }

    throw Exception(errorMessage);
  }

  /// Gets any DummyJSON user using their user ID.
  ///
  /// This method fixes your:
  /// "getUserById isn't defined for UserService" error.
  Future<UserModel> getUserById(int userId) async {
    /// Check memory first.
    if (_userCache.containsKey(userId)) {
      return _userCache[userId]!;
    }

    final Uri uri = Uri.parse(
      '$host/users/$userId',
    );

    final http.Response response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data =
          jsonDecode(response.body);

      final UserModel user =
          UserModel.fromJson(data);

      /// Cache user for later posts/comments.
      _userCache[userId] = user;

      return user;
    }

    throw Exception(
      'Failed to load user $userId. '
      'Status code: ${response.statusCode}',
    );
  }

  /// Save logged-in user to SharedPreferences.
  Future<void> saveUser(
    UserModel user,
  ) async {
    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    await prefs.setString(
      _userKey,
      jsonEncode(user.toJson()),
    );

    _userCache[user.id] = user;
  }

  /// Gets currently logged-in user.
  Future<UserModel?> getSavedUser() async {
    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    final String? savedUser =
        prefs.getString(_userKey);

    if (savedUser == null ||
        savedUser.isEmpty) {
      return null;
    }

    try {
      final Map<String, dynamic> data =
          jsonDecode(savedUser);

      final UserModel user =
          UserModel.fromJson(data);

      _userCache[user.id] = user;

      return user;
    } catch (_) {
      /// Stored user data is invalid.
      await prefs.remove(_userKey);

      return null;
    }
  }

  /// Used by SplashScreen.
  Future<bool> isLoggedIn() async {
    final UserModel? user =
        await getSavedUser();

    if (user == null) {
      return false;
    }

    return user.accessToken.isNotEmpty;
  }

  /// Sign out.
  Future<void> logout() async {
    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    await prefs.remove(_userKey);

    /// User cache is not login information, but clearing
    /// it ensures fresh data after another account logs in.
    _userCache.clear();
  }
}
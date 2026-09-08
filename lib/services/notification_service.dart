import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_notification.dart';

class NotificationService {
  static const String _key =
      'facebook_local_notifications';

  Future<void> addNotification({
    required String type,
    required String message,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final items =
        prefs.getStringList(_key) ?? [];

    final notification = AppNotification(
      id: DateTime.now()
          .microsecondsSinceEpoch
          .toString(),
      type: type,
      message: message,
      createdAt: DateTime.now(),
    );

    items.insert(
      0,
      jsonEncode(notification.toJson()),
    );

    // Don't let local history grow forever.
    if (items.length > 100) {
      items.removeRange(100, items.length);
    }

    await prefs.setStringList(
      _key,
      items,
    );
  }

  Future<List<AppNotification>>
      getNotifications() async {
    final prefs = await SharedPreferences.getInstance();

    final items =
        prefs.getStringList(_key) ?? [];

    final result = <AppNotification>[];

    for (final item in items) {
      try {
        result.add(
          AppNotification.fromJson(
            jsonDecode(item),
          ),
        );
      } catch (_) {}
    }

    return result;
  }

  Future<void> clearNotifications() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_key);
  }
}
import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import '../services/notification_service.dart';

class NotificationScreen
    extends StatefulWidget {
  const NotificationScreen({
    super.key,
  });

  @override
  State<NotificationScreen> createState() =>
      _NotificationScreenState();
}

class _NotificationScreenState
    extends State<NotificationScreen> {
  final NotificationService
      _notificationService =
      NotificationService();

  Future<List<AppNotification>>
      _loadNotifications() {
    return _notificationService
        .getNotifications();
  }

  Future<void> _clear() async {
    await _notificationService
        .clearNotifications();

    if (!mounted) return;

    setState(() {});
  }

  IconData _icon(String type) {
    switch (type) {
      case 'like':
        return Icons.thumb_up;
      case 'comment':
        return Icons.mode_comment;
      default:
        return Icons.notifications;
    }
  }

  String _timeAgo(DateTime date) {
    final difference =
        DateTime.now().difference(date);

    if (difference.inSeconds < 60) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    }

    return '${difference.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<
        List<AppNotification>>(
      future: _loadNotifications(),
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child:
                CircularProgressIndicator(),
          );
        }

        final notifications =
            snapshot.data ?? [];

        if (notifications.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                Icon(
                  Icons
                      .notifications_none,
                  size: 65,
                  color: Colors.grey,
                ),
                SizedBox(height: 12),
                Text(
                  'No notifications yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Likes and comments will appear here.',
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          child: ListView(
            children: [
              Padding(
                padding:
                    const EdgeInsets
                        .fromLTRB(
                  16,
                  12,
                  8,
                  6,
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Recent Activity',
                        style:
                            TextStyle(
                          fontSize: 19,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _clear,
                      child: const Text(
                        'Clear',
                      ),
                    ),
                  ],
                ),
              ),

              ...notifications.map(
                (notification) {
                  return ListTile(
                    leading:
                        CircleAvatar(
                      backgroundColor:
                          const Color(
                        0xFF1877F2,
                      ),
                      child: Icon(
                        _icon(
                          notification
                              .type,
                        ),
                        color:
                            Colors.white,
                      ),
                    ),
                    title: Text(
                      notification
                          .message,
                    ),
                    subtitle: Text(
                      _timeAgo(
                        notification
                            .createdAt,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
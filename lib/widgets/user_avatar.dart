import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/user_service.dart';

class UserAvatar extends StatefulWidget {
  final int userId;
  final double radius;
  final String? imageUrl;

  const UserAvatar({
    super.key,
    required this.userId,
    this.radius = 22,
    this.imageUrl,
  });

  @override
  State<UserAvatar> createState() =>
      _UserAvatarState();
}

class _UserAvatarState
    extends State<UserAvatar> {
  final UserService _userService =
      UserService();

  UserModel? user;

  bool loading = true;

  @override
  void initState() {
    super.initState();

    _loadUser();
  }

  @override
  void didUpdateWidget(
    covariant UserAvatar oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.userId != widget.userId ||
        oldWidget.imageUrl != widget.imageUrl) {
      _loadUser();
    }
  }

  Future<void> _loadUser() async {
    /// If an image was already supplied,
    /// there is no reason to call the API.
    if (widget.imageUrl != null &&
        widget.imageUrl!.trim().isNotEmpty) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      return;
    }

    /// Invalid user IDs use the placeholder.
    if (widget.userId <= 0) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      return;
    }

    if (mounted) {
      setState(() {
        loading = true;
      });
    }

    try {
      final UserModel loadedUser =
          await _userService.getUserById(
        widget.userId,
      );

      if (!mounted) return;

      setState(() {
        user = loadedUser;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    String? image;

    if (widget.imageUrl != null &&
        widget.imageUrl!.trim().isNotEmpty) {
      image = widget.imageUrl;
    } else if (user != null &&
        user!.image.isNotEmpty) {
      image = user!.image;
    }

    return CircleAvatar(
      radius: widget.radius,
      backgroundColor:
          Colors.grey.shade300,

      backgroundImage:
          image != null && image.isNotEmpty
              ? CachedNetworkImageProvider(
                  image,
                )
              : null,

      child: image == null || image.isEmpty
          ? loading
              ? SizedBox(
                  width: widget.radius,
                  height: widget.radius,
                  child:
                      const CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : Icon(
                  Icons.person,
                  size: widget.radius,
                  color:
                      Colors.grey.shade700,
                )
          : null,
    );
  }
}
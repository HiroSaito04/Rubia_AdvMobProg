import 'package:flutter/material.dart';

class FacebookLogo extends StatelessWidget {
  final double iconSize;
  final double textSize;
  final Color? color;
  final bool showText;

  const FacebookLogo({
    super.key,
    this.iconSize = 42,
    this.textSize = 32,
    this.color,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    final logoColor =
        color ?? const Color(0xFF1877F2);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.facebook,
          size: iconSize,
          color: logoColor,
        ),
        if (showText) ...[
          const SizedBox(width: 6),
          Text(
            'facebook',
            style: TextStyle(
              fontFamily: 'Klavika',
              fontSize: textSize,
              fontWeight: FontWeight.bold,
              color: logoColor,
            ),
          ),
        ],
      ],
    );
  }
}
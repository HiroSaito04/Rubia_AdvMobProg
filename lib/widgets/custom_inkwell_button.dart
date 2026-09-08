import 'package:flutter/material.dart';

class CustomInkwellButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final String text;
  final Color? color;

  const CustomInkwellButton({
    super.key,
    required this.onTap,
    required this.icon,
    required this.text,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 12,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: color,
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                fontFamily: 'Frutiger',
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

class CustomInfo extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const CustomInfo({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Frutiger',
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontFamily: 'Frutiger',
        ),
      ),
    );
  }
}
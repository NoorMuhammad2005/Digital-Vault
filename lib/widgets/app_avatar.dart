import 'package:flutter/material.dart';

import '../models/app_user.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    required this.user,
    this.radius = 24,
    super.key,
  });

  final AppUser user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFDDF8F3),
      child: Text(
        user.initials,
        style: TextStyle(
          color: const Color(0xFF0E8D7E),
          fontWeight: FontWeight.w800,
          fontSize: radius * 0.58,
        ),
      ),
    );
  }
}

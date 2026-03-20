// profile_header.dart
import 'package:flutter/material.dart';

class ProfileHeader extends StatelessWidget {
  final String profilePic;
  final String username;
  final String email;
  final String? bio;

  const ProfileHeader({
    super.key,
    required this.profilePic,
    required this.username,
    required this.email,
    this.bio,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundImage: NetworkImage(profilePic),
        ),
        const SizedBox(height: 16),
        Text(
          username,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          email,
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
        if (bio != null) ...[
          const SizedBox(height: 8),
          Text(
            bio!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

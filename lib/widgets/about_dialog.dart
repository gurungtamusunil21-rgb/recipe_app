import 'package:flutter/material.dart';

const String kStudentName = 'Gurung Sunil';
const String kStudentId = '2024991139';
const String kStudentEmail = 'gurungtamusunil21@gmail.com';

Future<void> openAboutDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      return AlertDialog(
        title: const Text('About this app'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 44,
              child: ClipOval(
                child: Image.asset(
                  'assets/about/me.jpg',
                  fit: BoxFit.cover,
                  width: 88,
                  height: 88,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.person, size: 44),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(kStudentName, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('Student ID: $kStudentId', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(kStudentEmail, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            const Text(
              'Glamourous Food Recipe — a recipe browser built with Flutter using data from TheMealDB.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

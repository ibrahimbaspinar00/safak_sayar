import 'package:flutter/material.dart';

void showAppSnackBar(BuildContext context, String message) {
  if (!context.mounted) {
    return;
  }

  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) {
    return;
  }

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

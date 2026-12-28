import 'package:flutter/material.dart';
import 'package:jim_bro/widgets/glass.dart';

/// Whether the database couldn't do something. What it throws has another type on each platform.
bool isDataProblem(Object error) => '$error'.contains('SqliteException');

bool _isOpen = false;

/// Says that something wasn't saved. This is for every place that doesn't notice it itself.
Future<void> showDataProblem(BuildContext context) async {
  if (_isOpen) return; // one of them is enough when several things fail
  _isOpen = true;
  try {
    await showGlassDialog<void>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: const Text('Not saved'),
        content: const Text("Your last change couldn't be saved. Check whether your device still has free space, then try again."),
        actions: [ElevatedButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK'))],
      ),
    );
  } finally {
    _isOpen = false;
  }
}

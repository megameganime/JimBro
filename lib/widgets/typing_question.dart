import 'package:flutter/material.dart';
import 'package:jim_bro/widgets/glass.dart';

/// Asks whether what was typed is right although it's unusual. True without any [questions].
Future<bool> confirmTyped(BuildContext context, List<String> questions) async =>
    questions.isEmpty ||
    (await showGlassDialog<bool>(
          context: context,
          builder: (ctx) => GlassDialog(
            title: const Text('Is that right?'),
            content: Text(questions.join('\n\n')),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Change')),
              ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text("It's right")),
            ],
          ),
        ) ??
        false);

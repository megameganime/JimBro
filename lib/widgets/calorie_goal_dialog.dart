import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_stats.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';

/// Lets the user set how many calories they want to eat per day. Offers [recommended] when it
/// is known. Returns whether a goal was saved.
Future<bool> showCalorieGoalDialog(BuildContext context, {int? goal, int? recommended}) async {
  final controller = TextEditingController(text: goal?.toString());
  String? error;
  final saved = await showGlassDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => GlassDialog(
        title: const Text('Calorie Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Per day (kcal)', errorText: error),
            ),
            if (recommended != null) ...[
              const SizedBox(height: 12),
              ActionChip(
                avatar: const Icon(Icons.auto_graph, size: 18),
                label: Text('Recommended: $recommended kcal'),
                onPressed: () => controller.text = '$recommended',
              ),
            ],
            const SizedBox(height: 12),
            Text('What you burn is added on top.', style: TextStyle(fontSize: 13, color: context.palette.muted)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final goal = tryParseCalories(controller.text) ?? 0;
              if (goal == 0) return setDialogState(() => error = 'Enter a valid number');
              await StorageService.saveCalorieGoal(goal);
              await Reminders.instance.update();
              if (ctx.mounted) Navigator.of(ctx).pop(true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
  return saved ?? false;
}

import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';

/// The protein eaten on a day next to the goal, which can be changed by tapping it. Empty for users
/// who don't log foods.
class ProteinRow extends StatelessWidget {
  final CaloriePlan plan;
  final DateTime day;
  final Future<void> Function() onChanged;

  const ProteinRow({super.key, required this.plan, required this.day, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    if (!plan.knowsProtein) return const SizedBox.shrink();
    final p = context.palette, eaten = plan.proteinOn(day), goal = plan.proteinGoal;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: plan.analysis.isMinor
          ? null
          : () async {
              if (await _askGoal(context, plan)) await onChanged();
            },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 16,
                children: [
                  Text('Protein', style: TextStyle(color: p.ink2)),
                  Text(goal == null ? '$eaten g' : '$eaten of $goal g', style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
                ],
              ),
            ),
            if (goal != null) ...[
              const SizedBox(height: 5),
              GradientBar(value: eaten / goal, height: 8, semanticLabel: 'Protein compared to the goal'),
            ],
          ],
        ),
      ),
    );
  }
}

Future<bool> _askGoal(BuildContext context, CaloriePlan plan) async {
  final recommended = plan.analysis.recommendedProtein;
  final controller = TextEditingController(text: plan.proteinGoal?.toString());
  String? error;
  final saved = await showGlassDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => GlassDialog(
        title: const Text('Protein goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Per day (g)', errorText: error),
            ),
            if (recommended != null) ...[
              const SizedBox(height: 12),
              ActionChip(
                avatar: const Icon(Icons.auto_graph, size: 18),
                label: Text('Recommended: $recommended g'),
                onPressed: () => controller.text = '$recommended',
              ),
            ],
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final goal = int.tryParse(controller.text.trim());
              if (goal == null || goal < 1 || goal > 500) return setDialogState(() => error = 'Enter a number up to 500');
              // the recommended goal follows the weight
              await StorageService.saveProteinGoal(goal == recommended ? null : goal);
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

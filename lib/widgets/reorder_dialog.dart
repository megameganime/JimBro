import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';

/// Lets the user drag [labels] into a different order. Returns the old index of every entry
/// in its new place, or null if the user cancels.
Future<List<int>?> showReorderDialog(BuildContext context, {required String title, required List<String> labels}) {
  final order = [for (var i = 0; i < labels.length; i++) i];
  return showGlassDialog<List<int>>(
    context: context,
    barrierDismissible: false, // a stray tap outside must not discard the new order
    builder: (_) => StatefulBuilder(
      builder: (context, setState) {
        final rowHeight = MediaQuery.textScalerOf(context).scale(16) * 1.5 + 32;
        final available = MediaQuery.sizeOf(context).height - 240;
        return GlassDialog(
          title: Text(title),
          content: SizedBox(
            width: 440,
            height: min(labels.length * rowHeight, max(150, available)),
            child: ReorderableListView.builder(
              buildDefaultDragHandles: false,
              proxyDecorator: (child, _, _) => Material(
                color: context.palette.surface,
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: context.palette.line),
                ),
                child: child,
              ),
              itemCount: order.length,
              onReorderItem: (from, to) => setState(() => order.insert(to, order.removeAt(from))),
              itemBuilder: (context, index) => Material(
                key: ValueKey(order[index]),
                type: MaterialType.transparency,
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 0, 8),
                        child: Text(labels[order[index]], style: TextStyle(fontSize: 16, color: context.palette.ink)),
                      ),
                    ),
                    ReorderableDragStartListener(
                      index: index,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.grab,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Icon(Icons.drag_handle, semanticLabel: 'Move', color: context.palette.muted),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.of(context).pop(order), child: const Text('Done')),
          ],
        );
      },
    ),
  );
}

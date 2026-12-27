import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/suggest_field.dart';

/// Which note it is, with the icon that tells them apart.
enum NoteKind {
  pinned(Icons.push_pin_outlined, 'Every time'),
  lastTime(Icons.history, 'Last time'),
  today(Icons.sticky_note_2_outlined, 'Note');

  const NoteKind(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// A note as text, with an icon for its [kind].
class NoteText extends StatelessWidget {
  final String note;
  final NoteKind kind;

  /// Null when it can't be changed here.
  final VoidCallback? onTap;

  const NoteText(this.note, {super.key, this.kind = NoteKind.today, this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2, right: 6),
            child: Icon(kind.icon, size: 16, color: p.muted, semanticLabel: kind.label),
          ),
          Expanded(child: Text(note, style: TextStyle(color: p.ink2, fontSize: 13, height: 1.4))),
        ],
      ),
    );
    return onTap == null ? text : InkWell(borderRadius: BorderRadius.circular(12), onTap: onTap, child: text);
  }
}

/// Everything written down about an exercise. Takes no space when there is nothing.
class ExerciseNotes extends StatelessWidget {
  final String? pinned;
  final String? lastTime;
  final String? today;
  final VoidCallback? onTap;

  const ExerciseNotes({super.key, this.pinned, this.lastTime, this.today, this.onTap});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pinned case final note?) NoteText(note, kind: NoteKind.pinned, onTap: onTap),
          if (lastTime case final note?) NoteText(note, kind: NoteKind.lastTime, onTap: onTap),
          if (today case final note?) NoteText(note, onTap: onTap),
        ],
      );
}

/// Lets the user change the [note] of an exercise and the one that is shown every time, which is
/// saved here. Returns the new note, which is empty when it was removed, or null if cancelled.
Future<String?> editExerciseNotes(BuildContext context, String exercise, {String? note}) async {
  final pinned = (await StorageService.getPinnedNotes())[StorageService.exerciseKey(exercise)];
  final options = await StorageService.getExerciseNotes(exercise);
  if (!context.mounted) return null;
  final today = TextEditingController(text: note), always = TextEditingController(text: pinned);
  return _showNoteDialog(
    context,
    title: exercise,
    fields: [
      _field(today, 'Note for this workout', options),
      const SizedBox(height: 12),
      _field(always, 'Show every time', options),
    ],
    onSave: () async {
      if (always.text.trim() != (pinned ?? '')) await StorageService.savePinnedNote(exercise, always.text);
      return today.text.trim();
    },
  );
}

/// Lets the user change only the note that is shown every time. Returns whether it was saved.
Future<bool> editPinnedNote(BuildContext context, String exercise, {String? note}) async {
  final options = await StorageService.getExerciseNotes(exercise);
  if (!context.mounted) return false;
  final controller = TextEditingController(text: note);
  final saved = await _showNoteDialog(
    context,
    title: exercise,
    fields: [_field(controller, 'Show every time', options)],
    onSave: () async {
      await StorageService.savePinnedNote(exercise, controller.text);
      return controller.text;
    },
  );
  return saved != null;
}

/// Lets the user change the note about a whole workout. Returns it like [editExerciseNotes].
Future<String?> editWorkoutNote(BuildContext context, {String? note}) async {
  final options = await StorageService.getWorkoutNotes();
  if (!context.mounted) return null;
  final controller = TextEditingController(text: note);
  return _showNoteDialog(
    context,
    title: 'Workout note',
    fields: [_field(controller, 'Note', options)],
    onSave: () async => controller.text.trim(),
  );
}

Widget _field(TextEditingController controller, String label, List<String> options) => SuggestField(
      controller: controller,
      options: options,
      maxLines: 5,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: label),
    );

Future<String?> _showNoteDialog(
  BuildContext context, {
  required String title,
  required List<Widget> fields,
  required Future<String> Function() onSave,
}) =>
    showGlassDialog<String>(
      context: context,
      barrierDismissible: false, // a stray tap outside must not discard what was typed
      builder: (ctx) => GlassDialog(
        title: Text(title),
        content: SizedBox(width: 420, child: Column(mainAxisSize: MainAxisSize.min, children: fields)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final note = await onSave();
              if (ctx.mounted) Navigator.of(ctx).pop(note);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

import 'package:flutter/material.dart';

/// Opens a menu on top of the button that [context] belongs to, and returns what was chosen.
///
/// A [PopupMenuButton] around a button would draw a second highlight behind it.
Future<T?> openMenu<T>(BuildContext context, List<PopupMenuEntry<T>> items) {
  final button = context.findRenderObject()! as RenderBox;
  final overlay = Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
  final area = button.localToGlobal(Offset.zero, ancestor: overlay) & button.size;
  return showMenu<T>(
    context: context,
    position: RelativeRect.fromRect(area, Offset.zero & overlay.size),
    items: items,
  );
}

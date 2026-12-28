import 'package:flutter/material.dart';
import 'package:jim_bro/models/workout_models.dart';

/// Lets the user choose one of the [templates] in a dropdown, or [none] of them. Long names need two
/// lines there, so the dropdown has to have no item height.
List<DropdownMenuItem<String?>> templateItems(List<WorkoutTemplate> templates, {String? none}) => [
      if (none != null) DropdownMenuItem(value: null, child: Text(none)),
      for (final template in templates)
        DropdownMenuItem(
          value: template.id,
          child: Text(template.isBuiltIn ? 'Built-in: ${template.name}' : template.name),
        ),
    ];

/// What the closed dropdown shows for each of the [templateItems]. It only has room for one line.
DropdownButtonBuilder selectedTemplate(List<WorkoutTemplate> templates, {String? none}) => (context) => [
      for (final name in [?none, for (final template in templates) template.name])
        Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
    ];

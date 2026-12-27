import 'package:flutter/material.dart';
import 'package:jim_bro/models/workout_models.dart';

/// Lets the user choose one of the [templates] in a dropdown, or [none] of them.
List<DropdownMenuItem<String?>> templateItems(List<WorkoutTemplate> templates, {String? none}) => [
      if (none != null) DropdownMenuItem(value: null, child: Text(none)),
      for (final template in templates)
        DropdownMenuItem(
          value: template.id,
          child: Text(
            template.isBuiltIn ? 'Built-in: ${template.name}' : template.name,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ];

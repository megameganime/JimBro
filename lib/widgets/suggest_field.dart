import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jim_bro/models/weight_unit.dart' show tryParseDecimal;
import 'package:jim_bro/theme/theme.dart';

/// Text field that suggests [options] while typing. Tapping one fills it in.
class SuggestField extends StatefulWidget {
  final TextEditingController controller;

  /// Best suggestions first.
  final Iterable<String> options;
  final InputDecoration decoration;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;

  /// More than one lets long text wrap; it never contains a line break.
  final int maxLines;
  final ValueChanged<String>? onChanged;

  const SuggestField({
    super.key,
    required this.controller,
    required this.options,
    this.decoration = const InputDecoration(),
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  State<SuggestField> createState() => _SuggestFieldState();
}

class _SuggestFieldState extends State<SuggestField> {
  final FocusNode _focusNode = FocusNode();

  // false after tapping somewhere else, until the user taps the field or goes on typing
  final ValueNotifier<bool> _open = ValueNotifier(true);

  @override
  void dispose() {
    _focusNode.dispose();
    _open.dispose();
    super.dispose();
  }

  /// Options that start with the text, then those that contain all of its words.
  Iterable<String> _matches(String input) {
    final text = input.trim().toLowerCase();
    final words = text.split(RegExp(r'\s+'));
    final starting = <String>{}, containing = <String>{};
    for (final option in widget.options) {
      final lower = option.trim().toLowerCase();
      if (lower == text) return const []; // nothing left to complete
      if (lower.isEmpty) continue;
      if (lower.startsWith(text)) {
        starting.add(option);
      } else if (words.every(lower.contains)) {
        containing.add(option);
      }
    }
    // fields for numbers are often right above the buttons, so cover less
    final isNumeric = widget.keyboardType?.index == TextInputType.number.index;
    return starting.followedBy(containing).take(isNumeric ? 3 : 8);
  }

  void _onTapOutside(PointerDownEvent event) {
    _open.value = false;
    // phones keep their keyboard open, like for any other text field
    final isPhone = const {TargetPlatform.android, TargetPlatform.iOS}.contains(defaultTargetPlatform);
    if (!isPhone) _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<String>(
      textEditingController: widget.controller,
      focusNode: _focusNode,
      optionsBuilder: (value) => _matches(value.text),
      optionsViewOpenDirection: OptionsViewOpenDirection.mostSpace,
      onSelected: widget.onChanged,
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) => TextField(
        controller: controller,
        focusNode: focusNode,
        decoration: widget.decoration,
        minLines: 1,
        maxLines: widget.maxLines,
        keyboardType: widget.keyboardType ?? TextInputType.text,
        textCapitalization: widget.textCapitalization,
        inputFormatters: [FilteringTextInputFormatter.singleLineFormatter],
        onTap: () => _open.value = true,
        onChanged: (text) {
          _open.value = true;
          widget.onChanged?.call(text);
        },
        onTapOutside: _onTapOutside,
      ),
      optionsViewBuilder: (context, onSelected, options) => ValueListenableBuilder(
        valueListenable: _open,
        builder: (context, open, child) => open ? child! : const SizedBox.shrink(),
        child: _Options(options: options.toList(), onSelected: onSelected),
      ),
    );
  }
}

class _Options extends StatelessWidget {
  final List<String> options;
  final ValueChanged<String> onSelected;

  const _Options({required this.options, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final highlighted = AutocompleteHighlightedOption.of(context);
    return Material(
      elevation: 6,
      color: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: p.line)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: min(220, MediaQuery.sizeOf(context).height * 0.4)),
        child: ListView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          itemCount: options.length,
          itemBuilder: (context, index) {
            final option = options[index];
            // a number is never split over two lines, even next to a narrow field
            final isNumber = tryParseDecimal(option) != null;
            return InkWell(
              onTap: () => onSelected(option),
              child: Container(
                alignment: Alignment.centerLeft,
                constraints: const BoxConstraints(minHeight: 44),
                color: index == highlighted ? p.soft : null,
                padding: EdgeInsets.symmetric(horizontal: isNumber ? 8 : 12, vertical: 8),
                child: isNumber ? FittedBox(fit: BoxFit.scaleDown, child: Text(option)) : Text(option),
              ),
            );
          },
        ),
      ),
    );
  }
}

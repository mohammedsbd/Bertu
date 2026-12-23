import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting.dart';

/// Asks for one number. Returns null when the user cancels.
Future<double?> askNumber(
  BuildContext context, {
  required String title,
  required String unit,
  required int min,
  required int max,
  bool decimal = false,
}) async {
  final text = await showDialog<String>(
    context: context,
    builder: (_) => _EntryDialog(
      title: title,
      unit: unit,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      formatters: [
        FilteringTextInputFormatter.allow(
          decimal ? RegExp(r'^\d*\.?\d*') : RegExp(r'\d'),
        ),
      ],
      validator: (text) {
        final value = double.tryParse(text);
        return value != null && value >= min && value <= max
            ? null
            : 'Enter a number from ${min.grouped} to ${max.grouped}';
      },
    ),
  );
  return text == null ? null : double.parse(text);
}

/// Asks for a short text. Returns null when the user cancels.
Future<String?> askText(
  BuildContext context, {
  required String title,
  String initial = '',
}) async {
  final text = await showDialog<String>(
    context: context,
    builder: (_) => _EntryDialog(title: title, initial: initial, maxLines: 4),
  );
  return text?.trim();
}

class _EntryDialog extends StatefulWidget {
  const _EntryDialog({
    required this.title,
    this.initial = '',
    this.unit,
    this.keyboardType,
    this.formatters,
    this.validator,
    this.maxLines = 1,
  });

  final String title;
  final String initial;
  final String? unit;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? formatters;

  /// Returns a message when the text is not right.
  final String? Function(String text)? validator;
  final int maxLines;

  @override
  State<_EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<_EntryDialog> {
  late final _controller = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final error = widget.validator?.call(_controller.text);
    if (error == null) {
      Navigator.of(context).pop(_controller.text);
    } else {
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 1,
        maxLines: widget.maxLines,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.formatters,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          suffixText: widget.unit,
          errorText: _error,
          errorMaxLines: 2,
        ),
        onSubmitted: widget.maxLines == 1 ? (_) => _save() : null,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

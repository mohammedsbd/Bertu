import 'package:material_ui/material_ui.dart';

import '../../../app/spacing.dart';

class EmailField extends StatelessWidget {
  const EmailField({required this.controller, super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(labelText: 'Email'),
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.email],
      validator: (value) {
        final looksRight = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
            .hasMatch(value?.trim() ?? '');
        return looksRight ? null : 'Enter an email like name@example.com';
      },
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.controller,
    required this.onSubmitted,
    this.isNew = false,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onSubmitted;

  /// True when the user is choosing a password, false when logging in.
  final bool isNew;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      decoration: InputDecoration(
        labelText: 'Password',
        helperText: widget.isNew ? 'At least 8 characters' : null,
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Show password' : 'Hide password',
          icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
      textInputAction: TextInputAction.done,
      autofillHints: [
        widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
      ],
      onFieldSubmitted: (_) => widget.onSubmitted(),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Enter your password';
        if (widget.isNew && value.length < 8) return 'Use 8 characters or more';
        return null;
      },
    );
  }
}

/// A problem with the whole form, such as a wrong password.
class FormError extends StatelessWidget {
  const FormError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Semantics(
      liveRegion: true,
      child: Row(
        spacing: AppSpacing.s,
        children: [
          Icon(Icons.error_outline, color: color),
          Expanded(
            child: Text(message, style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }
}

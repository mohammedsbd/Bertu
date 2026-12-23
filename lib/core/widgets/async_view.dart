import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/spacing.dart';

/// Shows loading, error or data, so no screen forgets a state.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    required this.value,
    required this.onRetry,
    required this.builder,
    super.key,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const Center(child: CircularProgressIndicator.adaptive()),
      error: (_, _) => MessageView(
        title: 'We could not load this',
        body: 'Your data is safe. Try again in a moment.',
        actionLabel: 'Try again',
        onAction: onRetry,
      ),
      data: builder,
    );
  }
}

/// A short message with one action. Used for empty and error states.
class MessageView extends StatelessWidget {
  const MessageView({
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            Text(body, textAlign: TextAlign.center),
            if (actionLabel case final label?)
              OutlinedButton(onPressed: onAction, child: Text(label)),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../core/widgets/async_view.dart';

/// Holds the place of a screen the team has not built yet.
class ComingNextScreen extends StatelessWidget {
  const ComingNextScreen({required this.title, required this.body, super.key});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: MessageView(title: 'Coming next', body: body),
  );
}

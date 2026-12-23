import 'package:material_ui/material_ui.dart';

import '../../../app/spacing.dart';
import '../../../core/permissions/permission_list.dart';
import '../../../core/widgets/centered_page.dart';

/// The parts of the phone that Stride may use.
class DevicesScreen extends StatelessWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connected devices')),
      body: CenteredPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.m,
          children: [
            Text('This phone', style: Theme.of(context).textTheme.titleMedium),
            const PermissionList(),
          ],
        ),
      ),
    );
  }
}

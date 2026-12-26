import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

/// `ProviderScope` holds the state of every Riverpod provider.
void main() => runApp(const ProviderScope(child: BertuApp()));

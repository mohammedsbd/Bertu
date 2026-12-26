import 'package:material_ui/material_ui.dart';

import '../features/home/presentation/home_screen.dart';
import 'theme.dart';

class BertuApp extends StatelessWidget {
  const BertuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bertu',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: const HomeScreen(),
    );
  }
}

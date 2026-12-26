import 'package:material_ui/material_ui.dart';

void main() => runApp(const BertuApp());

class BertuApp extends StatelessWidget {
  const BertuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bertu',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Image.asset('assets/logo.png', width: 96, height: 96),
              const Text('Bertu'),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(const OzonHelperApp());
}

class OzonHelperApp extends StatelessWidget {
  const OzonHelperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ozon Хелпер',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF005BFF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}
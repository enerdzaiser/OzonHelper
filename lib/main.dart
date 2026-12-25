import 'package:material_ui/material_ui.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(const CourierHelperApp());
}

class CourierHelperApp extends StatelessWidget {
  const CourierHelperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Помощник авто курьера',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00695C),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}
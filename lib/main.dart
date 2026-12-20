import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const PokeScanApp());
}

class PokeScanApp extends StatelessWidget {
  const PokeScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PokéScan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.red,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

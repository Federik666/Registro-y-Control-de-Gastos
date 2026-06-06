import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const RegistroGastosApp());
}

class RegistroGastosApp extends StatelessWidget {
  const RegistroGastosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Registro y Control de Gastos',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

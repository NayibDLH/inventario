import 'package:flutter/material.dart';
import 'inventario_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Inventario Pro',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1F4D54),
          primary: const Color(0xFF1F4D54),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7F8),
      ),
      home: const InventarioPage(),
    );
  }
}

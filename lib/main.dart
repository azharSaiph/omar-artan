import 'package:flutter/material.dart';

import 'data/brand_colors.dart';
import 'screens/documentary_screen.dart';

void main() {
  runApp(const OmarDocumentaryApp());
}

class OmarDocumentaryApp extends StatelessWidget {
  const OmarDocumentaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Journey of a Champion',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Brand.darkMaroon,
        colorScheme: const ColorScheme.dark(
          primary: Brand.coralRed,
          onPrimary: Brand.white,
          surface: Brand.darkMaroon,
          onSurface: Brand.white,
        ),
        useMaterial3: true,
      ),
      home: const DocumentaryScreen(),
    );
  }
}

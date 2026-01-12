import 'package:flutter/material.dart';
import 'package:pdf_csv/home_screen.dart';
import 'package:pdf_csv/pdf.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await loadPdfFonts();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, theme: ThemeData.light(), home: HomeScreen());
  }
}

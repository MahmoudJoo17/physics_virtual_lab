import 'package:flutter/material.dart';
import 'pages/free_fall_page.dart'; // تأكد إن الملف موجود في المسار ده

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FreeFallPage(),
    );
  }
}

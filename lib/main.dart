import 'package:flutter/material.dart';
import 'home_page.dart';

void main() {
  runApp(const PhysicsVirtualLab());
}

class PhysicsVirtualLab extends StatelessWidget {
  const PhysicsVirtualLab({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

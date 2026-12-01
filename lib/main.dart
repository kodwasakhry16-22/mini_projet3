
import 'package:flutter/material.dart';
import '../screens/home_page.dart';
void main() {
  runApp(const DiscoverTunisia());
}

class DiscoverTunisia extends StatelessWidget {
  const DiscoverTunisia({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Discover Tunisia',
      theme: ThemeData(
        primaryColor: const Color(0xFF183D32),
        scaffoldBackgroundColor: const Color(0xFFF5F6F2),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

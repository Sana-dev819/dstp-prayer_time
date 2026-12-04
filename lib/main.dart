import 'package:flutter/material.dart';
import 'package:prayer_time/prayer_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: PrayerTimeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

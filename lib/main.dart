import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/story_screen.dart';

void main() {
  runApp(const ProviderScope(child: PebloApp()));
}

class PebloApp extends StatelessWidget {
  const PebloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Story Buddy',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFFF9F0),
        primaryColor: const Color(0xFFFF6B35),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6B35),
          secondary: const Color(0xFF4ECDC4),
        ),
        fontFamily: 'ComicSans', // Replace with any kid-friendly font you like
      ),
      home: const StoryScreen(),
    );
  }
}

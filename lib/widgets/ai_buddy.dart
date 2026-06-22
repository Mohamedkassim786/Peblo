import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/story_provider.dart';

class AIBuddy extends ConsumerWidget {
  const AIBuddy({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(storyStateProvider);
    final isHappy = state.answeredCorrectly;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      height: 180,
      width: 180,
      decoration: BoxDecoration(
        color: isHappy ? const Color(0xFF4ECDC4) : const Color(0xFFFF6B35),
        borderRadius: BorderRadius.circular(42),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 16, offset: Offset(0, 10)),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 20,
            left: 24,
            child: Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: Color.fromRGBO(255, 255, 255, 0.4),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: 24,
            right: 24,
            child: Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                color: Color.fromRGBO(255, 255, 255, 0.45),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildEye(),
                  const SizedBox(width: 18),
                  _buildEye(),
                ],
              ),
              const SizedBox(height: 18),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 88,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Center(
                  child: Icon(
                    isHappy ? Icons.sentiment_very_satisfied : Icons.tag_faces,
                    size: 32,
                    color: isHappy ? const Color(0xFF4ECDC4) : const Color(0xFFFF6B35),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEye() {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: const Center(
        child: Icon(Icons.circle, size: 8, color: Color(0xFF4ECDC4)),
      ),
    );
  }
}

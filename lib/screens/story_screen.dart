import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import '../providers/story_provider.dart';
import '../services/tts_service.dart';
import '../widgets/ai_buddy.dart';
import '../widgets/story_card.dart';
import '../widgets/quiz_card.dart';

class StoryScreen extends ConsumerStatefulWidget {
  const StoryScreen({super.key});

  @override
  ConsumerState<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends ConsumerState<StoryScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _onCorrectAnswer() {
    ref.read(storyStateProvider.notifier).setAnsweredCorrectly();
    _confettiController.play();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(storyStateProvider);
    final notifier = ref.read(storyStateProvider.notifier);

    return Scaffold(
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: -40,
            left: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: const BoxDecoration(
                color: Color.fromRGBO(255, 242, 230, 0.8),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: 100,
            right: -60,
            child: Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: Color.fromRGBO(78, 205, 196, 0.18),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    'Peblo Story Buddy',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'A joyful story and a playful quiz for Pip!',
                    style: TextStyle(fontSize: 16, color: Color(0xFF666666)),
                  ),
                  const SizedBox(height: 30),
                  const AIBuddy(),
                  const SizedBox(height: 32),

                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    child: state.ttsState == TtsState.error
                        ? Column(
                            key: const ValueKey('tts-error'),
                            children: [
                              const Text(
                                'Oops! I lost my voice. Try again?',
                                style: TextStyle(color: Colors.redAccent, fontSize: 18),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () => notifier.readStory(),
                                icon: const Icon(Icons.refresh, size: 24),
                                label: const Text('Try Again', style: TextStyle(fontSize: 18)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFF6B35),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                ),
                              ),
                            ],
                          )
                        : ElevatedButton.icon(
                            key: const ValueKey('tts-button'),
                            onPressed: (state.ttsState == TtsState.loading || state.ttsState == TtsState.playing)
                                ? null
                                : () => notifier.readStory(),
                            icon: const Icon(Icons.mic, size: 26),
                            label: Text(
                              state.ttsState == TtsState.playing
                                  ? 'Listening...' 
                                  : state.ttsState == TtsState.loading
                                      ? 'Getting story ready…'
                                      : state.ttsState == TtsState.done
                                          ? 'Read it again'
                                          : 'Read Me a Story',
                              style: const TextStyle(fontSize: 18),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF6B35),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              elevation: 6,
                            ),
                          ),
                  ),

                  const SizedBox(height: 28),

                  StoryCard(text: notifier.storyText),

                  const SizedBox(height: 36),

                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    child: state.showQuiz
                        ? Column(
                            key: const ValueKey('quiz-section'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (state.answeredCorrectly)
                                Container(
                                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                                  margin: const EdgeInsets.only(bottom: 20),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF4ECDC4),
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  child: const Text(
                                    'Success! You found Pip’s lost gear 🎉',
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: const [
                                    BoxShadow(color: Colors.black12, blurRadius: 14, offset: Offset(0, 8)),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Quiz Time!',
                                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      state.quiz.question,
                                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFF333333)),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 22),
                                    ...List.generate(state.quiz.options.length, (index) {
                                      return TweenAnimationBuilder<Offset>(
                                        tween: Tween<Offset>(begin: const Offset(0, 50), end: Offset.zero),
                                        duration: Duration(milliseconds: 380 + (index * 70)),
                                        curve: Curves.easeOutBack,
                                        builder: (context, offset, child) {
                                          return Transform.translate(
                                            offset: offset,
                                            child: child,
                                          );
                                        },
                                        child: QuizCard(
                                          option: state.quiz.options[index],
                                          isCorrect: state.quiz.options[index] == state.quiz.answer,
                                          onCorrect: _onCorrectAnswer,
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : Container(
                            key: const ValueKey('quiz-hint'),
                            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [
                                BoxShadow(color: Colors.black12, blurRadius: 14, offset: Offset(0, 8)),
                              ],
                            ),
                            child: Column(
                              children: const [
                                Text(
                                  'A fun quiz will appear once the story finishes.',
                                  style: TextStyle(fontSize: 18, color: Color(0xFF666666)),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Tip: Listen carefully to Pip’s story!',
                                  style: TextStyle(fontSize: 16, color: Color(0xFF999999)),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          
          // Full-screen burst of confetti
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirection: math.pi / 2,
            maxBlastForce: 5,
            minBlastForce: 2,
            emissionFrequency: 0.05,
            numberOfParticles: 50,
            gravity: 0.2,
            colors: const [Color(0xFFFF6B35), Color(0xFF4ECDC4), Colors.yellow, Colors.blue],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/tts_service.dart';
import '../services/quiz_service.dart';
import '../models/quiz_model.dart';

final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService();
  ref.onDispose(() => service.stop());
  return service;
});

final storyStateProvider = StateNotifierProvider<StoryNotifier, StoryState>((ref) {
  return StoryNotifier(ref.read(ttsServiceProvider));
});

class StoryState {
  final TtsState ttsState;
  final bool showQuiz;
  final bool answeredCorrectly;
  final QuizModel quiz;

  StoryState({
    this.ttsState = TtsState.idle,
    this.showQuiz = false,
    this.answeredCorrectly = false,
    required this.quiz,
  });

  StoryState copyWith({
    TtsState? ttsState,
    bool? showQuiz,
    bool? answeredCorrectly,
  }) {
    return StoryState(
      ttsState: ttsState ?? this.ttsState,
      showQuiz: showQuiz ?? this.showQuiz,
      answeredCorrectly: answeredCorrectly ?? this.answeredCorrectly,
      quiz: quiz,
    );
  }
}

class StoryNotifier extends StateNotifier<StoryState> {
  final TtsService _ttsService;
  final String storyText = "Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods...";

  StoryNotifier(this._ttsService) : super(StoryState(quiz: QuizService.getQuiz())) {
    _ttsService.onStateChanged = (newState) {
      // Reveal the quiz natively when the story text playback finishes
      bool showQ = state.showQuiz;
      if (newState == TtsState.done) {
        showQ = true;
      }
      state = state.copyWith(ttsState: newState, showQuiz: showQ);
    };
  }

  void readStory() {
    _ttsService.readStory(storyText);
  }
  
  void setAnsweredCorrectly() {
    state = state.copyWith(answeredCorrectly: true);
  }
}

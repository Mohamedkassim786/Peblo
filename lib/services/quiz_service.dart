import '../models/quiz_model.dart';

class QuizService {
  static QuizModel getQuiz() {
    // Data-driven quiz parsing, seamlessly handling any length of options
    final json = {
      "question": "What colour was Pip the Robot's lost gear?",
      "options": ["Red", "Green", "Blue", "Yellow"],
      "answer": "Blue"
    };
    return QuizModel.fromJson(json);
  }
}

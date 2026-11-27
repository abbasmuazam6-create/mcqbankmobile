import '../entities/question.dart';
import '../repositories/mcq_repository.dart';

class SubmitAnswerResult {
  const SubmitAnswerResult({
    required this.isCorrect,
    required this.correctIndex,
    required this.explanation,
  });

  final bool isCorrect;
  final int correctIndex;
  final String explanation;
}

class SubmitAnswer {
  SubmitAnswer(this._repository);

  final McqRepository _repository;

  Future<SubmitAnswerResult> call({
    required String attemptId,
    required Question question,
    required int selectedIndex,
    required String mode,
    required int timeTakenSec,
  }) async {
    final isCorrect = selectedIndex == question.correctIndex;

    await _repository.recordAttempt(
      attemptId: attemptId,
      questionId: question.id,
      selectedIndex: selectedIndex,
      isCorrect: isCorrect,
      mode: mode,
      timeTakenSec: timeTakenSec,
    );

    return SubmitAnswerResult(
      isCorrect: isCorrect,
      correctIndex: question.correctIndex,
      explanation: question.explanation,
    );
  }
}
import '../entities/question.dart';

abstract class McqRepository {
  Future<List<Question>> getQuestions({
    String? subject,
    String? chapter,
    String? difficulty,
    bool unattemptedOnly = false,
    int? limit,
  });

  Future<List<Question>> getDueMistakeQuestions({int limit = 20});

  Future<void> recordAttempt({
    required String attemptId,
    required String questionId,
    required int selectedIndex,
    required bool isCorrect,
    required String mode,
    required int timeTakenSec,
  });

  Future<void> toggleBookmark({
    required String questionId,
    required bool isBookmarked,
    String? folder,
  });
}
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/mcq_repository_impl.dart';
import '../../domain/entities/question.dart';
import '../../domain/repositories/mcq_repository.dart';
import '../../domain/usecases/submit_answer.dart';

final mcqRepositoryProvider = Provider<McqRepository>((ref) {
  return McqRepositoryImpl(
    database: ref.watch(appDatabaseProvider),
    syncQueue: ref.watch(syncQueueProvider),
  );
});

final submitAnswerUseCaseProvider = Provider<SubmitAnswer>((ref) {
  return SubmitAnswer(ref.watch(mcqRepositoryProvider));
});

final dueMistakesProvider = FutureProvider<List<Question>>((ref) {
  return ref.watch(mcqRepositoryProvider).getDueMistakeQuestions();
});
class Question {
  const Question({
    required this.id,
    required this.nodeId,
    required this.nodeLevel,
    required this.topicId,
    required this.path,
    required this.difficulty,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.isBookmarked = false,
    this.bookmarkFolder,
  });

  final String id;
  final String nodeId;
  final String nodeLevel;
  final String topicId;
  final List<String> path;
  final String difficulty;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final bool isBookmarked;
  final String? bookmarkFolder;
}
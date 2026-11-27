class ConflictResolver {
  const ConflictResolver();

  /// Server catalog content wins when pulling updated questions, videos, or PDFs.
  bool shouldApplyServerCatalog({
    required DateTime serverUpdatedAt,
    DateTime? localUpdatedAt,
  }) {
    if (localUpdatedAt == null) return true;
    return !serverUpdatedAt.isBefore(localUpdatedAt);
  }

  /// For student-owned items (custom MCQs, study blocks), latest timestamp wins.
  bool shouldKeepLocalMutation({
    required DateTime localUpdatedAt,
    required DateTime serverUpdatedAt,
  }) {
    return !localUpdatedAt.isBefore(serverUpdatedAt);
  }
}
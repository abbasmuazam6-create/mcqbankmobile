/// Helpers for the lecture videos, which the web app stores as YouTube ids
/// (`youtubeId`) rather than direct file links.
final RegExp _ytPattern = RegExp(
  r'(?:youtube\.com/(?:watch\?(?:.*&)?v=|embed/|shorts/|live/|v/)|youtu\.be/)([A-Za-z0-9_-]{11})',
);

/// Extracts an 11-character YouTube id from a URL or a bare id.
String? parseYouTubeId(String? input) {
  final s = (input ?? '').trim();
  if (s.isEmpty) return null;
  if (RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(s)) return s;
  return _ytPattern.firstMatch(s)?.group(1);
}

/// Picks the best playable address from a Firestore video document.
String videoUrlFromDoc(Map<String, dynamic> data) {
  final direct = (data['videoUrl'] ?? data['url'] ?? '').toString().trim();
  if (direct.isNotEmpty) return direct;
  final id = parseYouTubeId((data['youtubeId'] ?? '').toString());
  return id == null ? '' : 'https://youtu.be/$id';
}

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/fmge_models.dart';

/// One Telegram-backed streamer library (a Render server exposing
/// result.json and a stream path per message id).
class StreamSource {
  const StreamSource({
    required this.id,
    required this.tabLabel,
    required this.baseUrl,
  });

  final String id;
  final String tabLabel;
  final String baseUrl;

  Uri listUri(String key) =>
      Uri.parse('$baseUrl/result.json?key=${Uri.encodeQueryComponent(key)}');
  String streamUrl(int messageId) => '$baseUrl/stream/$messageId';

  /// Adds the library key to a stream URL belonging to this source.
  static String withKey(String url, String key) {
    if (key.isEmpty || url.contains('key=')) return url;
    for (final s in kStreamSources) {
      if (url.startsWith('${s.baseUrl}/')) {
        return '$url?key=${Uri.encodeQueryComponent(key)}';
      }
    }
    return url;
  }
}

/// Libraries shown in the app. Add a second entry here for the
/// "new version" group once its streamer exists; each source gets its
/// own tab on the Videos screen.
const List<StreamSource> kStreamSources = [
  StreamSource(
    id: 'ramya2023',
    tabLabel: 'Ramya 2023',
    baseUrl: 'https://prep-streamer.onrender.com',
  ),
];

const Map<String, String> _topicToSubject = {
  'anatomy': 'anatomy',
  'medicine': 'medicine',
  'psm': 'psm',
  'pediatrics': 'pediatrics',
  'pharma': 'pharmacology',
  'surgery': 'surgery',
  'pathology': 'pathology',
  'obs & gyn': 'obgyn',
  'physio prep': 'physiology',
  'microbiology': 'microbiology',
  'biochemietry prep': 'biochemistry',
  'ent': 'ent',
  'ophthalmology': 'ophthalmology',
  'fmt': 'forensic',
  'dermatology': 'dermatology',
  'orthopaedic': 'orthopedics',
  'radiology': 'radiology',
  'anesthesia': 'anesthesia',
  'psychaitry': 'psychiatry',
};

class StreamLibraryService {
  /// Fetches the live video list using the user's library [key]. Throws on network/HTTP/parse errors.
  /// [known] supplies richer metadata (faculty, chapter) by lecture id.
  static Future<List<VideoLecture>> fetch(
    StreamSource source,
    String key, {
    Map<String, VideoLecture> known = const {},
    Map<String, String> subjectFaculty = const {},
    Duration timeout = const Duration(seconds: 150),
  }) async {
    final response = await http.get(source.listUri(key)).timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Library HTTP ${response.statusCode}');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes))
        as Map<String, dynamic>;
    final messages = (decoded['messages'] as List<dynamic>?) ?? const [];
    final out = <VideoLecture>[];
    var order = 0;
    for (final raw in messages) {
      if (raw is! Map<String, dynamic>) continue;
      final mediaType = raw['media_type'];
      if (mediaType != 'video_file' && mediaType != 'video') continue;
      final mid = (raw['id'] as num?)?.toInt();
      if (mid == null) continue;
      final topic = ((raw['topic'] as String?) ?? '').toLowerCase().trim();
      final subjectId = _topicToSubject[topic] ?? 'anatomy';
      final id = 'stream_$mid';
      final old = known[id];
      var title = ((raw['text'] as String?) ?? (raw['file'] as String?) ?? '')
          .trim();
      title = title.replaceAll(
          RegExp(r'\.(mp4|mkv|mov|webm|avi|m4v)$', caseSensitive: false), '');
      if (title.isEmpty) title = 'Lecture $mid';
      final seconds = (raw['duration_seconds'] as num?)?.toDouble() ?? 0;
      out.add(VideoLecture(
        id: id,
        subjectId: old?.subjectId ?? subjectId,
        chapter: old?.chapter ?? (topic.isEmpty ? 'Lectures' : topic),
        title: old?.title ?? title,
        faculty: old?.faculty ?? subjectFaculty[subjectId] ?? 'FMGE Faculty',
        durationMinutes:
            seconds > 0 ? (seconds / 60).ceil() : (old?.durationMinutes ?? 35),
        sourceType: VideoSourceType.network,
        sourcePath: source.streamUrl(mid),
        edition: old?.edition ?? PrepLadderEdition.v6,
        isHighYield: old?.isHighYield ?? false,
        tags: [source.tabLabel],
        orderIndex: old?.orderIndex ?? order,
      ));
      order++;
    }
    return out;
  }
}

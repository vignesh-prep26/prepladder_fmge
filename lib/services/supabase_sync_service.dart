import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/fmge_models.dart';

/// Lightweight Supabase REST & Storage client using the public publishable key.
/// Server-only secret keys are intentionally NEVER stored in client code.
class SupabaseSyncService {
  SupabaseSyncService({
    http.Client? client,
    this.url = supabaseUrl,
    this.publishableKey = supabasePublishableKey,
  }) : _client = client ?? http.Client();

  static const String supabaseUrl = 'https://vmmyjyurfjwsrcjaoosx.supabase.co';
  static const String supabasePublishableKey =
      'sb_publishable_h6h_JPTjUTLqUUrAF8vXRw_NCZqJl0c';

  final http.Client _client;
  final String url;
  final String publishableKey;

  Map<String, String> get _headers => {
        'apikey': publishableKey,
        'Authorization': 'Bearer $publishableKey',
        'Content-Type': 'application/json',
        'Prefer': 'resolution=merge-duplicates,return=representation',
      };

  static const String setupSqlHint = '''
create table if not exists public.fmge_videos (
  id text primary key,
  edition text not null default 'v6',
  subject_id text not null,
  chapter text not null default 'General',
  title text not null,
  faculty text not null default 'PrepLadder Faculty',
  duration_minutes int not null default 40,
  video_url text not null,
  tags text[] not null default '{}',
  order_index int not null default 0
);
create table if not exists public.fmge_study_sync (
  profile_id text primary key,
  selected_goal text not null default 'FMGE',
  selected_edition text not null default 'v6',
  mcq_attempts jsonb not null default '{}'::jsonb,
  completed_videos text[] not null default '{}',
  video_progress jsonb not null default '{}'::jsonb,
  spark_reviews jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);''';

  Future<({bool ok, String message})> checkHealth() async {
    try {
      final res = await _client
          .get(
            Uri.parse('$url/rest/v1/fmge_videos?select=id&limit=1'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return (ok: true, message: 'Connected to Supabase (fmge_videos ready).');
      }
      if (res.statusCode == 404 || res.body.contains('PGRST205')) {
        return (
          ok: false,
          message:
              'Connected to Supabase, but tables are missing. Run supabase/schema.sql in SQL Editor.',
        );
      }
      return (
        ok: false,
        message: 'Supabase responded HTTP ${res.statusCode}: ${res.body}',
      );
    } catch (e) {
      return (ok: false, message: 'Network error reaching Supabase: $e');
    }
  }

  Future<List<VideoLecture>> fetchCloudVideos() async {
    final res = await _client
        .get(
          Uri.parse('$url/rest/v1/fmge_videos?select=*&order=order_index.asc'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 12));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Supabase fetch failed (${res.statusCode}): ${res.body}');
    }
    final rows = jsonDecode(res.body) as List<dynamic>;
    return rows.map((raw) {
      final r = raw as Map<String, dynamic>;
      return VideoLecture(
        id: r['id'] as String,
        subjectId: r['subject_id'] as String,
        chapter: r['chapter'] as String? ?? 'Cloud Library',
        title: r['title'] as String,
        faculty: r['faculty'] as String? ?? 'PrepLadder Faculty',
        durationMinutes: (r['duration_minutes'] as num?)?.toInt() ?? 40,
        sourceType: VideoSourceType.network,
        sourcePath: r['video_url'] as String,
        edition: PrepLadderEdition.fromId(r['edition'] as String?),
        isHighYield: true,
        tags: (r['tags'] as List<dynamic>?)?.cast<String>() ?? const ['Cloud'],
        orderIndex: (r['order_index'] as num?)?.toInt() ?? 0,
      );
    }).toList();
  }

  Future<void> publishVideoRecord(VideoLecture lecture) async {
    final res = await _client
        .post(
          Uri.parse('$url/rest/v1/fmge_videos'),
          headers: _headers,
          body: jsonEncode({
            'id': lecture.id,
            'edition': lecture.edition.id,
            'subject_id': lecture.subjectId,
            'chapter': lecture.chapter,
            'title': lecture.title,
            'faculty': lecture.faculty,
            'duration_minutes': lecture.durationMinutes,
            'video_url': lecture.sourcePath,
            'tags': lecture.tags,
            'order_index': lecture.orderIndex,
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(
        'Supabase video save failed (${res.statusCode}): ${res.body}',
      );
    }
  }

  Future<String> uploadVideoBytes({
    required String objectPath,
    required List<int> bytes,
    String contentType = 'video/mp4',
  }) async {
    final cleanPath = objectPath.replaceFirst(RegExp(r'^/+'), '');
    final res = await _client
        .post(
          Uri.parse('$url/storage/v1/object/fmge-videos/$cleanPath'),
          headers: {
            'apikey': publishableKey,
            'Authorization': 'Bearer $publishableKey',
            'Content-Type': contentType,
            'x-upsert': 'true',
          },
          body: bytes,
        )
        .timeout(const Duration(seconds: 45));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(
        'Supabase Storage upload failed (${res.statusCode}): ${res.body}',
      );
    }
    return '$url/storage/v1/object/public/fmge-videos/$cleanPath';
  }

  Future<void> pushStudySync({
    required String profileId,
    required Map<String, dynamic> payload,
  }) async {
    final body = {
      'profile_id': profileId,
      ...payload,
      'updated_at': DateTime.now().toIso8601String(),
    };
    final res = await _client
        .post(
          Uri.parse('$url/rest/v1/fmge_study_sync'),
          headers: _headers,
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 10));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(
        'Supabase study sync failed (${res.statusCode}): ${res.body}',
      );
    }
  }

  Future<Map<String, dynamic>?> pullStudySync(String profileId) async {
    final res = await _client
        .get(
          Uri.parse(
              '$url/rest/v1/fmge_study_sync?profile_id=eq.${Uri.encodeQueryComponent(profileId)}&select=*'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 10));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(
        'Supabase pull failed (${res.statusCode}): ${res.body}',
      );
    }
    final list = jsonDecode(res.body) as List<dynamic>;
    if (list.isEmpty) return null;
    return list.first as Map<String, dynamic>;
  }
}

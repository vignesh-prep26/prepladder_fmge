/// Access keys for the Telegram-backed streamer servers. Keys are never
/// bundled in the app; users enter them once in Me > Settings.
const String kMainStreamerBase = 'https://prep-streamer.onrender.com';
const String kPrepXStreamerBase = 'https://prep-streamer-ragu.onrender.com';

/// Adds the right library key to a stream URL, based on which server it is on.
String keyedStreamUrl(String url, {required String mainKey, required String prepxKey}) {
  if (url.contains('key=')) return url;
  String key = '';
  if (url.startsWith('$kMainStreamerBase/')) key = mainKey;
  if (url.startsWith('$kPrepXStreamerBase/')) key = prepxKey;
  if (key.isEmpty) return url;
  return '$url?key=${Uri.encodeQueryComponent(key)}';
}

bool isStreamerUrl(String url) =>
    url.startsWith('$kMainStreamerBase/') || url.startsWith('$kPrepXStreamerBase/');

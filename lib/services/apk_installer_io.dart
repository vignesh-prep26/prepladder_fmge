import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

const MethodChannel _updaterChannel = MethodChannel('prepladder_fmge/updater');

bool get supportsNativeApkInstall => Platform.isAndroid;

Future<String> downloadAndInstallApkFile(
  String apkUrl, {
  required void Function(double progress) onProgress,
}) async {
  if (!Platform.isAndroid) {
    return 'unsupported';
  }

  final client = http.Client();
  try {
    final request = http.Request('GET', Uri.parse(apkUrl));
    final response = await client.send(request);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('Download failed with HTTP ${response.statusCode}');
    }

    final totalBytes = response.contentLength ?? 0;
    final tempDir = await getTemporaryDirectory();
    final outFile = File('${tempDir.path}/prepladder_fmge_update.apk');
    final sink = outFile.openWrite();

    var received = 0;
    await for (final chunk in response.stream) {
      sink.add(chunk);
      received += chunk.length;
      if (totalBytes > 0) {
        onProgress((received / totalBytes).clamp(0.0, 1.0));
      }
    }
    await sink.flush();
    await sink.close();

    onProgress(1.0);

    final result = await _updaterChannel.invokeMethod<String>(
      'installApk',
      {'path': outFile.path},
    );
    return result ?? 'launched';
  } finally {
    client.close();
  }
}

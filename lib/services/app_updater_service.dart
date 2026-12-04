import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import 'apk_installer_stub.dart'
    if (dart.library.io) 'apk_installer_io.dart';

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.version,
    required this.buildNumber,
    required this.apkUrl,
    this.windowsUrl,
    this.releaseNotes = '',
    this.forceUpdate = false,
  });

  final String version;
  final int buildNumber;
  final String apkUrl;
  final String? windowsUrl;
  final String releaseNotes;
  final bool forceUpdate;

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    return AppUpdateInfo(
      version: (json['version'] as String?) ?? '1.0.0',
      buildNumber: (json['buildNumber'] as num?)?.toInt() ?? 1,
      apkUrl: (json['apkUrl'] as String?) ?? '',
      windowsUrl: json['windowsUrl'] as String?,
      releaseNotes: (json['releaseNotes'] as String?) ?? '',
      forceUpdate: (json['forceUpdate'] as bool?) ?? false,
    );
  }
}

class AppVersionSummary {
  const AppVersionSummary({
    required this.version,
    required this.buildNumber,
  });

  final String version;
  final int buildNumber;
}

class AppUpdaterService {
  static bool get canInstallApkDirectly => supportsNativeApkInstall;

  static Future<AppVersionSummary> currentAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final build = int.tryParse(info.buildNumber) ?? 1;
      return AppVersionSummary(
        version: info.version.isEmpty ? '1.0.0' : info.version,
        buildNumber: build,
      );
    } catch (_) {
      return const AppVersionSummary(version: '1.0.0', buildNumber: 1);
    }
  }

  static AppUpdateInfo? parseUpdateIfNewer(
    String jsonBody,
    int currentBuildNumber,
  ) {
    final decoded = jsonDecode(jsonBody) as Map<String, dynamic>;
    final remote = AppUpdateInfo.fromJson(decoded);
    if (remote.buildNumber > currentBuildNumber && remote.apkUrl.isNotEmpty) {
      return remote;
    }
    return null;
  }

  static Future<AppUpdateInfo?> checkForUpdate(
    String manifestUrl, {
    http.Client? client,
  }) async {
    final trimmed = manifestUrl.trim();
    if (trimmed.isEmpty) return null;

    final current = await currentAppVersion();
    final httpClient = client ?? http.Client();
    try {
      final response = await httpClient
          .get(Uri.parse(trimmed))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('HTTP ${response.statusCode} while checking version.json');
      }
      return parseUpdateIfNewer(response.body, current.buildNumber);
    } finally {
      if (client == null) {
        httpClient.close();
      }
    }
  }

  static Future<String> downloadAndInstallApk(
    String apkUrl, {
    required void Function(double progress) onProgress,
  }) {
    return downloadAndInstallApkFile(apkUrl, onProgress: onProgress);
  }
}

Future<String> downloadAndInstallApkFile(
  String apkUrl, {
  required void Function(double progress) onProgress,
}) async {
  return 'unsupported';
}

bool get supportsNativeApkInstall => false;

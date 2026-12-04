import 'dart:io';

Future<List<String>> scanVideoPathsInFolder(
  String folderPath,
  Set<String> supportedExtensions,
) async {
  final dir = Directory(folderPath);
  if (!await dir.exists()) return const [];

  final foundPaths = <String>[];
  await for (final entity in dir.list(recursive: true, followLinks: false)) {
    if (entity is File) {
      final path = entity.path;
      final dot = path.lastIndexOf('.');
      if (dot > 0) {
        final ext = path.substring(dot).toLowerCase();
        if (supportedExtensions.contains(ext)) {
          foundPaths.add(path);
        }
      }
    }
  }
  foundPaths.sort();
  return foundPaths;
}

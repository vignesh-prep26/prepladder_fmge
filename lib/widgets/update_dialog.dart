import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/app_updater_service.dart';
import '../theme/app_theme.dart';

Future<void> showUpdateAvailableDialog(
  BuildContext context,
  AppUpdateInfo update,
) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: !update.forceUpdate,
    builder: (ctx) => _UpdateAvailableDialog(update: update),
  );
}

class _UpdateAvailableDialog extends StatefulWidget {
  const _UpdateAvailableDialog({required this.update});

  final AppUpdateInfo update;

  @override
  State<_UpdateAvailableDialog> createState() => _UpdateAvailableDialogState();
}

class _UpdateAvailableDialogState extends State<_UpdateAvailableDialog> {
  bool _downloading = false;
  double _progress = 0;
  String? _statusMessage;

  Future<void> _startUpdate() async {
    setState(() {
      _downloading = true;
      _progress = 0;
      _statusMessage = null;
    });
    try {
      final outcome = await AppUpdaterService.downloadAndInstallApk(
        widget.update.apkUrl,
        onProgress: (p) {
          if (!mounted) return;
          setState(() => _progress = p);
        },
      );
      if (!mounted) return;
      setState(() {
        _downloading = false;
        if (outcome == 'permission_required') {
          _statusMessage =
              'Please allow "Install unknown apps" in Android Settings, then tap Download & Install again.';
        } else if (outcome == 'unsupported') {
          _statusMessage =
              'Direct APK install runs on Android devices. Copy the download link below on desktop/web.';
        } else {
          _statusMessage = 'Android installer opened! Tap Install to update.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _statusMessage = 'Update download failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final update = widget.update;
    final isAndroid = AppUpdaterService.canInstallApkDirectly;

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.system_update_rounded, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text('Update Available (v${update.version})'),
          ),
        ],
      ),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Build #${update.buildNumber} is ready.',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            if (update.releaseNotes.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(update.releaseNotes),
            ],
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: SelectableText(
                isAndroid
                    ? update.apkUrl
                    : (update.windowsUrl?.isNotEmpty == true
                        ? update.windowsUrl!
                        : update.apkUrl),
                style: const TextStyle(fontSize: 12),
              ),
            ),
            if (_downloading) ...[
              const SizedBox(height: 14),
              LinearProgressIndicator(value: _progress > 0 ? _progress : null),
              const SizedBox(height: 6),
              Text(
                _progress > 0
                    ? 'Downloading APK: ${(_progress * 100).toStringAsFixed(0)}%'
                    : 'Downloading APK...',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (_statusMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _statusMessage!,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (!update.forceUpdate)
          TextButton(
            onPressed: _downloading ? null : () => Navigator.of(context).pop(),
            child: const Text('Later'),
          ),
        OutlinedButton.icon(
          onPressed: () async {
            final link = isAndroid
                ? update.apkUrl
                : (update.windowsUrl?.isNotEmpty == true
                    ? update.windowsUrl!
                    : update.apkUrl);
            await Clipboard.setData(ClipboardData(text: link));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Download link copied.')),
            );
          },
          icon: const Icon(Icons.copy_rounded, size: 18),
          label: const Text('Copy Link'),
        ),
        if (isAndroid)
          FilledButton.icon(
            onPressed: _downloading ? null : _startUpdate,
            icon: const Icon(Icons.download_rounded),
            label: const Text('Download & Install'),
          ),
      ],
    );
  }
}

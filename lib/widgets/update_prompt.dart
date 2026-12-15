import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../services/update_service.dart';

/// Checks for updates. With [silent], only a found update is shown (used at
/// startup); otherwise "up to date" and errors are reported too.
Future<void> checkForUpdates(
  BuildContext context, {
  bool silent = false,
}) async {
  final info = await PackageInfo.fromPlatform();
  UpdateInfo? update;
  try {
    update = await UpdateService.check(info.version);
  } catch (e) {
    if (!silent && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.updateCheckFailed('$e'))));
    }
    return;
  }
  if (!context.mounted) return;
  if (update == null) {
    if (!silent) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.upToDate(info.version))));
    }
    return;
  }
  final u = update;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.system_update),
      title: Text(l10n.updateAvailable(u.version)),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.currentVersion(info.version)),
              if (u.notes.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(u.notes.trim()),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.later),
        ),
        FilledButton.icon(
          icon: const Icon(Icons.download),
          label: Text(l10n.download),
          onPressed: () {
            Navigator.pop(ctx);
            launchUrl(
              Uri.parse(u.downloadUrl ?? u.pageUrl),
              mode: LaunchMode.externalApplication,
            );
          },
        ),
      ],
    ),
  );
}

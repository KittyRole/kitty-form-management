import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../app.dart';
import '../services/crypto_service.dart';
import '../l10n/l10n.dart';
import '../services/update_service.dart';
import '../widgets/update_prompt.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.palette_outlined),
          title: Text(l10n.appearance),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode),
                  label: Text(l10n.light),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode),
                  label: Text(l10n.dark),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto),
                  label: Text(l10n.followSystem),
                ),
              ],
              selected: {state.themeMode},
              onSelectionChanged: (v) => state.setSettings(theme: v.first),
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.translate),
          title: Text(l10n.language),
          trailing: DropdownButton<String?>(
            value: state.localeCode,
            items: [
              DropdownMenuItem(value: null, child: Text(l10n.followSystem)),
              const DropdownMenuItem(value: 'zh', child: Text('繁體中文')),
              const DropdownMenuItem(value: 'en', child: Text('English')),
            ],
            onChanged: (v) => state.setLocale(v),
          ),
        ),
        const Divider(),
        SwitchListTile(
          title: Text(l10n.rocDateSetting),
          subtitle: Text(l10n.rocDateSettingHint),
          value: state.rocDate,
          onChanged: (v) => state.setSettings(roc: v),
        ),
        SwitchListTile(
          title: Text(l10n.showIdInForm),
          subtitle: Text(l10n.showIdInFormHint),
          value: state.showIdInForm,
          onChanged: (v) => state.setSettings(showId: v),
        ),
        SwitchListTile(
          title: Text(l10n.autoDetectPii),
          subtitle: Text(l10n.autoDetectPiiHint),
          value: state.autoDetectPii,
          onChanged: (v) => state.setSettings(autoDetect: v),
        ),
        ListTile(
          title: Text(l10n.autoLock),
          trailing: DropdownButton<int>(
            value: state.autoLockMinutes,
            items: [
              DropdownMenuItem(value: 0, child: Text(l10n.off)),
              DropdownMenuItem(value: 5, child: Text(l10n.min5)),
              DropdownMenuItem(value: 10, child: Text(l10n.min10)),
              DropdownMenuItem(value: 30, child: Text(l10n.min30)),
            ],
            onChanged: (v) => state.setSettings(lockMinutes: v),
          ),
        ),
        ListTile(
          title: Text(l10n.changeMasterPassword),
          leading: const Icon(Icons.key),
          onTap: () => _changePassword(context),
        ),
        const Divider(),
        if (UpdateService.supported) ...[
          SwitchListTile(
            secondary: const Icon(Icons.update),
            title: Text(l10n.autoCheckUpdates),
            subtitle: Text(l10n.autoCheckUpdatesHint),
            value: state.autoCheckUpdates,
            onChanged: (v) => state.setSettings(autoUpdate: v),
          ),
          ListTile(
            leading: const Icon(Icons.system_update_alt),
            title: Text(l10n.checkUpdates),
            onTap: () => checkForUpdates(context),
          ),
        ],
        FutureBuilder<PackageInfo>(
          future: PackageInfo.fromPlatform(),
          builder: (context, snap) {
            final version = snap.data == null
                ? ''
                : '${snap.data!.version}+${snap.data!.buildNumber}';
            return AboutListTile(
              icon: const Icon(Icons.info_outline),
              applicationName: l10n.appTitle,
              applicationVersion: l10n.version(version),
              applicationIcon: const Icon(Icons.assignment, size: 48),
              applicationLegalese: '© kittyrole',
              aboutBoxChildren: [
                const SizedBox(height: 16),
                Text(l10n.appDescription),
              ],
              child: Text(l10n.about),
            );
          },
        ),
      ],
    );
  }

  Future<void> _changePassword(BuildContext context) async {
    final state = AppScope.of(context);
    final oldC = TextEditingController();
    final newC = TextEditingController();
    final new2C = TextEditingController();
    String? err;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          Future<void> ok() async {
            if (newC.text.length < 6) {
              return setS(() => err = l10n.newPasswordTooShort);
            }
            if (newC.text != new2C.text) {
              return setS(() => err = l10n.newPasswordMismatch);
            }
            try {
              await state.repo.changePassword(oldC.text, newC.text);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.masterPasswordChanged)),
                );
              }
            } on DecryptException {
              setS(() => err = l10n.currentPasswordWrong);
            }
          }

          return AlertDialog(
            title: Text(l10n.changeMasterPassword),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: oldC,
                    obscureText: true,
                    keyboardType: TextInputType.visiblePassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    enableIMEPersonalizedLearning: false,
                    smartDashesType: SmartDashesType.disabled,
                    smartQuotesType: SmartQuotesType.disabled,
                    decoration: InputDecoration(
                      labelText: l10n.currentPassword,
                    ),
                  ),
                  TextField(
                    controller: newC,
                    obscureText: true,
                    keyboardType: TextInputType.visiblePassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    enableIMEPersonalizedLearning: false,
                    smartDashesType: SmartDashesType.disabled,
                    smartQuotesType: SmartQuotesType.disabled,
                    decoration: InputDecoration(labelText: l10n.newPassword),
                  ),
                  TextField(
                    controller: new2C,
                    obscureText: true,
                    keyboardType: TextInputType.visiblePassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    enableIMEPersonalizedLearning: false,
                    smartDashesType: SmartDashesType.disabled,
                    smartQuotesType: SmartQuotesType.disabled,
                    decoration: InputDecoration(
                      labelText: l10n.repeatNewPassword,
                    ),
                  ),
                  if (err != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        err!,
                        style: TextStyle(
                          color: Theme.of(ctx).colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              FilledButton(onPressed: ok, child: Text(l10n.change)),
            ],
          );
        },
      ),
    );
  }
}

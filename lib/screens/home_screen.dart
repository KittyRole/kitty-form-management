import 'package:flutter/material.dart';

import '../app.dart';
import '../models/form_template.dart';
import '../services/roc_date.dart';
import '../widgets/password_dialog.dart';
import '../widgets/transfer.dart';
import '../services/update_service.dart';
import '../widgets/update_prompt.dart';
import 'records_view_screen.dart';
import 'settings_screen.dart';
import 'template_editor_screen.dart';
import '../l10n/l10n.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onLock;
  const HomeScreen({super.key, required this.onLock});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    // Quietly check for a newer release once per unlock.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          UpdateService.supported &&
          AppScope.of(context).autoCheckUpdates) {
        checkForUpdates(context, silent: true);
      }
    });
  }

  static List<(IconData, IconData, String)> get _dests => [
    (Icons.table_chart_outlined, Icons.table_chart, l10n.viewForms),
    (Icons.edit_note_outlined, Icons.edit_note, l10n.manageForms),
    (Icons.settings_outlined, Icons.settings, l10n.settings),
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final body = switch (_tab) {
      0 => _TemplateList(manage: false),
      1 => _TemplateList(manage: true),
      _ => const SettingsScreen(),
    };
    final appBar = AppBar(
      title: Text(_dests[_tab].$3),
      actions: [
        PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'import') importTemplates(context);
            if (v == 'export') {
              exportTemplates(
                context,
                state.templates,
                l10n.allTemplatesFileName,
              );
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'import', child: Text(l10n.import)),
            PopupMenuItem(value: 'export', child: Text(l10n.exportAll)),
          ],
        ),
        Builder(
          builder: (context) {
            final dark = Theme.of(context).brightness == Brightness.dark;
            return IconButton(
              tooltip: dark ? l10n.switchToLight : l10n.switchToDark,
              icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () => state.setSettings(
                theme: dark ? ThemeMode.light : ThemeMode.dark,
              ),
            );
          },
        ),
        IconButton(
          tooltip: l10n.lock,
          onPressed: widget.onLock,
          icon: const Icon(Icons.lock),
        ),
      ],
    );
    final fab = _tab == 1
        ? FloatingActionButton.extended(
            onPressed: () => _create(context),
            icon: const Icon(Icons.add),
            label: Text(l10n.newTemplate),
          )
        : null;

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth >= 600) {
          return Scaffold(
            appBar: appBar,
            floatingActionButton: fab,
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _tab,
                  labelType: NavigationRailLabelType.all,
                  onDestinationSelected: (i) => setState(() => _tab = i),
                  destinations: [
                    for (final d in _dests)
                      NavigationRailDestination(
                        icon: Icon(d.$1),
                        selectedIcon: Icon(d.$2),
                        label: Text(d.$3),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            ),
          );
        }
        return Scaffold(
          appBar: appBar,
          floatingActionButton: fab,
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              for (final d in _dests)
                NavigationDestination(
                  icon: Icon(d.$1),
                  selectedIcon: Icon(d.$2),
                  label: d.$3,
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _create(BuildContext context) async {
    final state = AppScope.of(context);
    final name = await promptText(
      context,
      l10n.newTemplateTitle,
      l10n.templateName,
    );
    if (name == null || name.trim().isEmpty || !context.mounted) return;
    final t = state.newTemplate(name.trim());
    await state.saveTemplate(t);
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TemplateEditorScreen(templateId: t.id)),
    );
  }
}

Future<String?> promptText(
  BuildContext context,
  String title,
  String label, {
  String initial = '',
}) {
  final c = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: c,
        autofocus: true,
        decoration: InputDecoration(labelText: label),
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, c.text),
          child: Text(l10n.ok),
        ),
      ],
    ),
  );
}

class _TemplateList extends StatelessWidget {
  final bool manage;
  const _TemplateList({required this.manage});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (state.templates.isEmpty) {
      return Center(child: Text(l10n.noTemplates, textAlign: TextAlign.center));
    }
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 700) {
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (final t in state.templates)
                Card(
                  child: ListTile(
                    leading: Icon(manage ? Icons.edit_note : Icons.table_chart),
                    title: Text(t.name),
                    subtitle: Text(
                      l10n.fieldsAndRecords(t.fields.length, t.records.length),
                    ),
                    onTap: () => _open(context, t),
                    trailing: manage
                        ? _menu(context, t)
                        : const Icon(Icons.chevron_right),
                  ),
                ),
            ],
          );
        }
        return GridView(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 440,
            mainAxisExtent: 168,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          children: [for (final t in state.templates) _card(context, t)],
        );
      },
    );
  }

  void _open(BuildContext context, FormTemplate t) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => manage
          ? TemplateEditorScreen(templateId: t.id)
          : RecordsViewScreen(templateId: t.id),
    ),
  );

  Widget _card(BuildContext context, FormTemplate t) {
    final theme = Theme.of(context);
    final last = t.records.isEmpty
        ? null
        : t.records
              .map((r) => r.updatedAt)
              .reduce((a, b) => a.isAfter(b) ? a : b);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context, t),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    manage ? Icons.edit_note : Icons.table_chart,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      t.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (manage) _menu(context, t),
                ],
              ),
              const Spacer(),
              Wrap(
                spacing: 8,
                children: [
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text(l10n.fieldsCount(t.fields.length)),
                  ),
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text(l10n.recordsCount(t.records.length)),
                  ),
                ],
              ),
              if (last != null)
                Text(
                  l10n.lastUpdated(
                    RocDate.format(
                      RocDate.isoOf(last.toLocal()),
                      roc: AppScope.of(context).rocDate,
                    ),
                    last.toLocal().toString().substring(11, 16),
                  ),
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menu(BuildContext context, FormTemplate t) {
    final state = AppScope.of(context);
    return PopupMenuButton<String>(
      onSelected: (v) async {
        switch (v) {
          case 'rename':
            final n = await promptText(
              context,
              l10n.rename,
              l10n.templateName,
              initial: t.name,
            );
            if (n != null && n.trim().isNotEmpty) {
              t.name = n.trim();
              await state.saveTemplate(t);
            }
          case 'dup':
            await state.duplicate(t);
          case 'export':
            if (context.mounted) await exportTemplates(context, [t], t.name);
          case 'exportSchema':
            if (context.mounted) {
              await exportTemplateOnly(context, t);
            }
          case 'delete':
            if (context.mounted &&
                await confirmDialog(
                  context,
                  l10n.deleteTemplate,
                  l10n.confirmDeleteTemplate(t.name, t.records.length),
                )) {
              await state.deleteTemplate(t.id);
            }
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'rename', child: Text(l10n.rename)),
        PopupMenuItem(value: 'dup', child: Text(l10n.duplicateTemplate)),
        PopupMenuItem(
          value: 'exportSchema',
          child: Text(l10n.exportTemplateOnly),
        ),
        PopupMenuItem(
          value: 'export',
          child: Text(l10n.exportTemplateWithRecords),
        ),
        PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
      ],
    );
  }
}

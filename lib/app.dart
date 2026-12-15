import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/app_state.dart';
import 'data/storage_repository.dart';
import 'screens/home_screen.dart';
import 'screens/unlock_screen.dart';
import 'theme.dart';
import 'l10n/l10n.dart';

/// Gives descendants access to [AppState].
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

class KittyFormApp extends StatefulWidget {
  final StorageRepository repo;
  const KittyFormApp({super.key, required this.repo});

  @override
  State<KittyFormApp> createState() => _KittyFormAppState();
}

class _KittyFormAppState extends State<KittyFormApp> {
  late final AppState state = AppState(widget.repo);
  final _navKey = GlobalKey<NavigatorState>();
  Timer? _idle;

  void _resetIdle() {
    _idle?.cancel();
    if (!widget.repo.isUnlocked || state.autoLockMinutes <= 0) return;
    _idle = Timer(Duration(minutes: state.autoLockMinutes), _lock);
  }

  void _lock() {
    _idle?.cancel();
    _navKey.currentState?.popUntil((r) => r.isFirst);
    state.lock();
    setState(() {});
  }

  Future<void> _onUnlocked() async {
    await state.load();
    setState(() {});
    _resetIdle();
  }

  @override
  void dispose() {
    _idle?.cancel();
    super.dispose();
  }

  /// Resolve the UI language (setting or system) and update the global
  /// [l10n] before the widget tree below rebuilds.
  Locale _applyLocale() {
    final locale = resolveAppLocale(
      state.localeCode,
      WidgetsBinding.instance.platformDispatcher.locale,
    );
    setAppLocale(locale);
    return locale;
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = widget.repo.isUnlocked;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => AppScope(
        state: state,
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _resetIdle(),
          child: MaterialApp(
            navigatorKey: _navKey,
            locale: _applyLocale(),
            supportedLocales: supportedAppLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            onGenerateTitle: (_) => l10n.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: state.themeMode,
            scrollBehavior: const AppScrollBehavior(),
            home: unlocked
                ? HomeScreen(onLock: _lock)
                : UnlockScreen(repo: widget.repo, onUnlocked: _onUnlocked),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../data/storage_repository.dart';
import '../services/crypto_service.dart';
import '../l10n/l10n.dart';

class UnlockScreen extends StatefulWidget {
  final StorageRepository repo;
  final Future<void> Function() onUnlocked;
  const UnlockScreen({super.key, required this.repo, required this.onUnlocked});

  @override
  State<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<UnlockScreen> {
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  String? _error;
  bool _busy = false;

  bool get _setup => !widget.repo.isInitialized;

  Future<void> _submit() async {
    setState(() => _error = null);
    if (_setup) {
      if (_pw.text.length < 6) {
        setState(() => _error = l10n.masterPasswordTooShort);
        return;
      }
      if (_pw.text != _pw2.text) {
        setState(() => _error = l10n.passwordsMismatch);
        return;
      }
    }
    setState(() => _busy = true);
    try {
      if (_setup) {
        await widget.repo.initialize(_pw.text);
      } else {
        await widget.repo.unlock(_pw.text);
      }
      await widget.onUnlocked();
    } on DecryptException {
      setState(() => _error = l10n.wrongMasterPassword);
    } catch (e) {
      setState(() => _error = l10n.errorOccurred('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_outline, size: 64),
                  const SizedBox(height: 16),
                  Text(
                    _setup ? l10n.setMasterPassword : l10n.unlockTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (_setup)
                    Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        l10n.masterPasswordWarning,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _pw,
                    obscureText: true,
                    keyboardType: TextInputType.visiblePassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    enableIMEPersonalizedLearning: false,
                    smartDashesType: SmartDashesType.disabled,
                    smartQuotesType: SmartQuotesType.disabled,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: l10n.masterPassword,
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _setup ? null : _submit(),
                  ),
                  if (_setup) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _pw2,
                      obscureText: true,
                      keyboardType: TextInputType.visiblePassword,
                      autocorrect: false,
                      enableSuggestions: false,
                      enableIMEPersonalizedLearning: false,
                      smartDashesType: SmartDashesType.disabled,
                      smartQuotesType: SmartQuotesType.disabled,
                      decoration: InputDecoration(
                        labelText: l10n.repeatMasterPassword,
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                  ],
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_setup ? l10n.create : l10n.unlock),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

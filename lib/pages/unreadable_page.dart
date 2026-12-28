import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/main.dart';
import 'package:jim_bro/pages/home_page.dart';
import 'package:jim_bro/pages/setup_page.dart';
import 'package:jim_bro/services/files.dart';
import 'package:jim_bro/services/updates.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/theme/theme_provider.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/update_tile.dart';
import 'package:provider/provider.dart';

/// Shown instead of the app when the data can't be opened. It never changes the data.
class UnreadablePage extends StatefulWidget {
  const UnreadablePage({super.key});

  @override
  State<UnreadablePage> createState() => _UnreadablePageState();
}

class _UnreadablePageState extends State<UnreadablePage> {
  bool _isBusy = false;
  String? _message;

  /// Runs [action] and shows what it returns.
  Future<void> _run(Future<String?> Function() action) async {
    setState(() {
      _isBusy = true;
      _message = null;
    });
    final message = await action();
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      _message = message;
    });
  }

  // the first line says what is wrong, and the others are only about the code
  static String _describe(Object error) => "That didn't work. ${'$error'.split('\n').first}";

  Future<String?> _tryAgain() async {
    await AppDatabase.reopen();
    final bool isNew;
    try {
      isNew = await StorageService.needsSetup();
    } catch (error) {
      return _describe(error);
    }
    if (!mounted) return null;
    await Provider.of<ThemeProvider>(context, listen: false).load();
    await startServices();
    if (!mounted) return null;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => isNew ? const SetupPage() : const HomePage()),
    );
    return null;
  }

  Future<String?> _saveCopy() async {
    try {
      final bytes = await AppDatabase.readFile();
      if (bytes == null) return 'There is no file on this device.';
      return await Files.instance.save('jimbro.sqlite', bytes, mimeType: 'application/vnd.sqlite3') ? 'File saved.' : null;
    } catch (error) {
      return _describe(error);
    }
  }

  Future<String?> _update() async {
    try {
      final release = await Updates.instance.check();
      if (release == null) return 'There is no newer version yet.';
      if (mounted) await showUpdate(context, release);
      return null;
    } on UpdateException catch (error) {
      return error.message;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette, isNewer = AppDatabase.instance.isFromNewerApp;
    return GlassScaffold(
      body: Builder(
        builder: (context) => Center(
          child: SingleChildScrollView(
            padding: glassPagePadding(context, maxWidth: 440),
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionTitle(isNewer ? 'JimBro is too old' : "Your data can't be opened"),
                  const SizedBox(height: 12),
                  Text(
                    isNewer
                        ? 'A newer version saved your data. This one, ${Updates.instance.installed}, left it as it is.'
                        : 'Nothing was deleted.',
                    style: TextStyle(fontSize: 16, color: p.ink2, height: 1.4),
                  ),
                  const SizedBox(height: 20),
                  if (isNewer)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.system_update, size: 20),
                      label: const Text('Update'),
                      onPressed: _isBusy ? null : () => _run(_update),
                    )
                  else ...[
                    OutlinedButton.icon(
                      icon: const Icon(Icons.refresh, size: 20),
                      label: const Text('Try again'),
                      onPressed: _isBusy ? null : () => _run(_tryAgain),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.save_alt, size: 20),
                      label: const Text('Save a copy'),
                      onPressed: _isBusy ? null : () => _run(_saveCopy),
                    ),
                  ],
                  if (_message case final message?)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Semantics(liveRegion: true, child: Text(message, style: TextStyle(color: p.ink2))),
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

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/app_release.dart';
import 'package:jim_bro/services/updates.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';

/// Shows the version of the app, looks for a newer one and installs it.
class UpdateTile extends StatefulWidget {
  const UpdateTile({super.key});

  @override
  State<UpdateTile> createState() => _UpdateTileState();
}

class _UpdateTileState extends State<UpdateTile> {
  bool _checking = false;
  bool _isNewest = false;
  String? _error;

  Future<void> _check() async {
    setState(() {
      _checking = true;
      _isNewest = false;
      _error = null;
    });
    AppRelease? release;
    String? error;
    try {
      release = await Updates.instance.check();
      unawaited(StorageService.saveUpdateCheck()); // so the home page doesn't ask again today
    } on UpdateException catch (exception) {
      error = exception.message;
    }
    if (!mounted) return;
    setState(() {
      _checking = false;
      _isNewest = release == null && error == null;
      _error = error;
    });
    if (release != null) await showUpdate(context, release);
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return ListTile(
      leading: tileIcon(context, Icons.system_update),
      title: const Text('Check for updates'),
      subtitle: error != null
          ? Text(error, style: TextStyle(color: context.palette.red))
          : Text('Version ${Updates.instance.installed}${_isNewest ? ' is the newest' : ''}'),
      trailing: _checking
          ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, semanticsLabel: 'Checking'))
          : null,
      onTap: _checking ? null : _check,
    );
  }
}

/// Shows what is new in [release] and lets the user install it.
Future<void> showUpdate(BuildContext context, AppRelease release) => showGlassDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _UpdateDialog(release),
    );

class _UpdateDialog extends StatefulWidget {
  final AppRelease release;

  const _UpdateDialog(this.release);

  @override
  State<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<_UpdateDialog> {
  StreamSubscription<double>? _installing;

  /// How much was downloaded, from 0 to 1. Null while nothing is going on.
  double? _progress;
  UpdateException? _error;

  @override
  void dispose() {
    _installing?.cancel();
    super.dispose();
  }

  void _install() {
    setState(() {
      _progress = 0;
      _error = null;
    });
    _installing = Updates.instance.install(widget.release).listen(
      (progress) => setState(() => _progress = progress),
      onError: (Object error) => setState(() {
        _progress = null;
        _error = error is UpdateException ? error : UpdateException('$error');
      }),
      onDone: () {
        if (mounted) setState(() => _progress = null);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final release = widget.release, progress = _progress, error = _error;
    final needsWebsite = error?.needsWebsite ?? false;
    final button = switch (needsWebsite ? UpdateWay.website : Updates.instance.wayOf(release)) {
      UpdateWay.install => 'Update (${(Updates.instance.fileOf(release)!.bytes / 1e6).ceil()} MB)',
      UpdateWay.reload => 'Update',
      UpdateWay.website => 'Open website',
    };
    return GlassDialog(
      title: Text('New version ${release.version}'),
      // the notes can be long, so they make room for what matters now
      content: progress != null
          ? GradientBar(value: progress, semanticLabel: 'Downloaded')
          : error != null
              ? Text(error.message, style: TextStyle(color: context.palette.red))
              : _Notes(release.notes),
      actions: [
        // once everything is downloaded, the files are being replaced
        TextButton(
          onPressed: progress == 1 ? null : () => Navigator.of(context).pop(),
          child: Text(progress == null ? 'Later' : 'Cancel'),
        ),
        ElevatedButton(
          onPressed: progress != null
              ? null
              : needsWebsite
                  ? () => Updates.instance.openWebsite(release)
                  : _install,
          child: Text(button),
        ),
      ],
    );
  }
}

/// The headings and lists of CHANGELOG.md.
class _Notes extends StatelessWidget {
  final String notes;

  const _Notes(this.notes);

  @override
  Widget build(BuildContext context) {
    final lines = notes.split('\n').where((line) => line.trim().isNotEmpty).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, line) in lines.indexed)
          if (line.startsWith('#'))
            Padding(
              padding: EdgeInsets.only(top: index == 0 ? 0 : 12, bottom: 4),
              child: Text(
                line.replaceFirst(RegExp(r'^#+\s*'), ''),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          else if (line.startsWith('- '))
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [const Text('•  '), Expanded(child: Text(line.substring(2)))],
              ),
            )
          else
            Text(line),
      ],
    );
  }
}

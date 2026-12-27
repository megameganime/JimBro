import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';

/// Counts down the rest after a set, and says when it's over, also while the app is in the
/// background.
class RestBar extends StatefulWidget {
  /// What comes next, for the notification.
  final String next;
  final DateTime end;
  final Duration rest;

  /// Called with the new length when the user changes it.
  final ValueChanged<Duration> onChanged;

  /// Called when the rest is over or skipped.
  final VoidCallback onDone;

  const RestBar({
    super.key,
    required this.next,
    required this.end,
    required this.rest,
    required this.onChanged,
    required this.onDone,
  });

  /// Tests replace it to let time pass.
  static DateTime Function() clock = DateTime.now;

  static const step = Duration(seconds: 30);

  @override
  State<RestBar> createState() => _RestBarState();
}

class _RestBarState extends State<RestBar> {
  late final Timer _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  late final _lifecycle = AppLifecycleListener(onHide: _onHide, onShow: _onShow);
  bool _isHidden = false;
  bool _isOnTime = true;

  Duration get _left => widget.end.difference(RestBar.clock());

  @override
  void initState() {
    super.initState();
    _timer;
    _lifecycle;
    _checkOnTime();
  }

  Future<void> _checkOnTime() async {
    final isOnTime = await Reminders.instance.areOnTime();
    if (mounted) setState(() => _isOnTime = isOnTime);
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    if (_isHidden) Reminders.instance.notifications.cancelRest();
    super.dispose();
  }

  // the system may pause the app, so it has to know the time beforehand
  void _onHide() {
    _isHidden = true;
    Reminders.instance.notifications.planRest(widget.end, next: widget.next);
  }

  void _onShow() {
    _isHidden = false;
    Reminders.instance.notifications.cancelRest();
    _checkOnTime();
    _tick();
  }

  void _tick() {
    if (_left > Duration.zero) return setState(() {});
    // the notification does it otherwise
    if (_isHidden) return;
    // not when the user comes back long after it was over
    if (_left > const Duration(seconds: -2)) {
      HapticFeedback.vibrate();
      SystemSound.play(SystemSoundType.alert);
    }
    widget.onDone();
  }

  void _change(Duration by) {
    final rest = widget.rest + by;
    if (rest >= RestBar.step && rest <= const Duration(minutes: 15)) widget.onChanged(rest);
  }

  Widget _buildButton(String label, VoidCallback onPressed) => TextButton(
        style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8), minimumSize: const Size(48, 48)),
        onPressed: onPressed,
        child: Text(label),
      );

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final seconds = (_left.inMilliseconds / 1000).ceil().clamp(0, 15 * 60);
    final time = '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}';
    return GlassBar(
      edge: AxisDirection.up,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GradientBar(
                  value: seconds / widget.rest.inSeconds,
                  height: 5,
                  semanticLabel: 'Rest left',
                ),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(
                      'Rest $time',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: p.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  _buildButton('−30 s', () => _change(-RestBar.step)),
                  _buildButton('+30 s', () => _change(RestBar.step)),
                  _buildButton('Skip', widget.onDone),
                  if (!_isOnTime)
                    IconButton(
                      tooltip: 'Tell me on time',
                      icon: const Icon(Icons.alarm_on),
                      onPressed: Reminders.instance.requestOnTime,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

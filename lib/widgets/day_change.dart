import 'dart:async';

import 'package:flutter/material.dart';

/// For pages that show something for today. Apps stay open overnight, on phones in the background and
/// on computers in a window.
mixin DayChange<T extends StatefulWidget> on State<T> {
  /// Tests replace it to let a day pass.
  static DateTime Function() clock = DateTime.now;

  DateTime _day = DateUtils.dateOnly(clock());
  late final AppLifecycleListener _onReturn;
  late final Timer _timer;

  /// Called when a new day has started since [lastDay], to load everything again.
  void onNewDay(DateTime lastDay);

  @override
  void initState() {
    super.initState();
    _onReturn = AppLifecycleListener(onShow: _checkDay, onResume: _checkDay);
    // not one timer until midnight, because long timers stop while a computer sleeps
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _checkDay());
  }

  @override
  void dispose() {
    _timer.cancel();
    _onReturn.dispose();
    super.dispose();
  }

  void _checkDay() {
    final today = DateUtils.dateOnly(clock()), lastDay = _day;
    if (today == lastDay) return;
    _day = today;
    onNewDay(lastDay);
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';

/// Runs the last action given to [run] once [delay] has passed without
/// another call (search typing: 300 ms after the last key).
class Debouncer {
  Debouncer([this.delay = const Duration(milliseconds: 300)]);

  final Duration delay;
  Timer? _timer;
  VoidCallback? _pending;

  bool get isPending => _timer?.isActive ?? false;

  void run(VoidCallback action) {
    _timer?.cancel();
    if (delay == Duration.zero) {
      _pending = null;
      action();
      return;
    }
    _pending = action;
    _timer = Timer(delay, () {
      final pending = _pending;
      _pending = null;
      pending?.call();
    });
  }

  /// Runs the waiting action now (the keyboard's Search key).
  void flush() {
    final pending = _pending;
    cancel();
    pending?.call();
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    _pending = null;
  }

  void dispose() => cancel();
}

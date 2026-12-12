/// Local-only frequency policy. No advertising SDK or tracking.
class DiscoverAdPolicy {
  int _visits = 0;
  DateTime? _lastShown;
  static const interval = Duration(minutes: 5);

  bool onDiscoverOpened(DateTime now) {
    _visits++;
    if (_visits % 4 != 0) return false;
    final last = _lastShown;
    return last == null || now.difference(last) >= interval;
  }

  void markShown(DateTime now) {
    _lastShown = now;
  }
}

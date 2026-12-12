import 'discover_ad_policy.dart';

abstract class DiscoverAdProvider {
  Future<bool> showIfReady();
}

class DisabledDiscoverAdProvider implements DiscoverAdProvider {
  @override
  Future<bool> showIfReady() async => false;
}

class DiscoverAdService {
  DiscoverAdService({DiscoverAdProvider? provider})
      : _provider = provider ?? DisabledDiscoverAdProvider();

  final DiscoverAdProvider _provider;
  final DiscoverAdPolicy _policy = DiscoverAdPolicy();
  static const enabled = bool.fromEnvironment('ENABLE_DISCOVER_ADS');
  bool _busy = false;

  Future<void> beforeDiscover() async {
    if (!enabled || _busy) return;
    if (!_policy.onDiscoverOpened(DateTime.now())) return;
    _busy = true;
    try {
      if (await _provider.showIfReady()) {
        _policy.markShown(DateTime.now());
      }
    } catch (_) {
      // Advertising failure must never prevent normal navigation.
    } finally {
      _busy = false;
    }
  }
}

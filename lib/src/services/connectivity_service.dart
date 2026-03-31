import 'dart:async';
import 'dart:io';

import '../models.dart';

/// Lightweight connectivity checker used for reconnect UX and cached state UX.
class ConnectivityService {
  ConnectivityService._();
  static final ConnectivityService _instance = ConnectivityService._();
  factory ConnectivityService() => _instance;

  final _controller = StreamController<NetworkStatus>.broadcast();
  NetworkStatus _current = NetworkStatus.unknown;
  Timer? _timer;
  bool _started = false;
  bool _checking = false;

  Stream<NetworkStatus> get statusStream => _controller.stream;
  NetworkStatus get current => _current;

  void startMonitoring() {
    if (_started) return;
    _started = true;
    unawaited(_check());
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _check());
  }

  void stopMonitoring() {
    _timer?.cancel();
    _timer = null;
    _started = false;
  }

  Future<void> _check() async {
    if (_checking) return;
    _checking = true;
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      final isOnline = result.isNotEmpty && result.first.rawAddress.isNotEmpty;
      _emit(isOnline ? NetworkStatus.online : NetworkStatus.offline);
    } catch (_) {
      _emit(NetworkStatus.offline);
    } finally {
      _checking = false;
    }
  }

  void _emit(NetworkStatus next) {
    if (next == _current) return;
    _current = next;
    if (!_controller.isClosed) {
      _controller.add(_current);
    }
  }

  Future<bool> isOnline() async {
    await _check();
    return _current == NetworkStatus.online;
  }
}

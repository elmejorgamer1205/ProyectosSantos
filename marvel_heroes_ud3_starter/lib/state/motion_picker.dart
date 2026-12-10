import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import '../model/hero_item.dart';

class MotionPicker {
  static const double _shakeThreshold = 14.0;
  static const Duration _minInterval = Duration(seconds: 2);

  StreamSubscription<UserAccelerometerEvent>? _subscription;
  DateTime? _lastShake;
  final Random _random = Random();

  void start(List<HeroItem> Function() getCatalog,
      void Function(HeroItem) onShake, void Function(Object) onError) {
    _subscription?.cancel();
    _subscription = userAccelerometerEventStream().listen(
          (event) {
        final magnitude = sqrt(
          event.x * event.x + event.y * event.y + event.z * event.z,
        );
        if (magnitude <= _shakeThreshold) return;

        final now = DateTime.now();
        if (_lastShake != null &&
            now.difference(_lastShake!) < _minInterval) {
          return;
        }

        final catalog = getCatalog();
        if (catalog.isEmpty) return;

        _lastShake = now;
        onShake(catalog[_random.nextInt(catalog.length)]);
      },
      onError: onError,
      onDone: () => onError(StateError('El flujo del sensor se ha detenido')),
      cancelOnError: true,
    );
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
import 'dart:math';

Duration retryDelay(int failures, double jitter, [Duration? retryAfter]) {
  final retry = Duration(
    seconds: min(
      1800,
      (30 * (1 << min(6, failures)) * (0.9 + jitter * 0.2)).round(),
    ),
  );
  return retryAfter != null && retryAfter > retry ? retryAfter : retry;
}

/// Provides UTC timestamps for offline-safe growth calculations.
/// Accepts an injectable clock for deterministic unit testing.
class TimeService {
  TimeService({DateTime Function()? clock}) : _clock = clock ?? _defaultClock;

  final DateTime Function() _clock;

  static DateTime _defaultClock() => DateTime.now().toUtc();

  DateTime nowUtc() => _clock().toUtc();

  int nowEpochMs() => nowUtc().millisecondsSinceEpoch;

  /// Formats a remaining duration into a concise, cozy countdown string.
  static String formatRemaining(Duration duration) {
    if (duration <= Duration.zero) return 'Ready!';
    final totalSeconds = duration.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    if (minutes > 0) {
      return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
    }
    return '${seconds}s';
  }
}

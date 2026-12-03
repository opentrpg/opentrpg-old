import 'alert_cue.dart';

class AlertBurst {
  static const window = Duration(seconds: 3);

  DateTime? _at;
  int _rank = 1 << 30;
  DateTime? _catchUpUntil;
  bool _caughtUp = false;

  void catchUp(DateTime now) {
    _catchUpUntil = now.add(window);
    _caughtUp = false;
  }

  bool admit(AlertCue cue, DateTime now) {
    final catchUp = _catchUpUntil;
    if (catchUp != null && now.isBefore(catchUp)) {
      if (_caughtUp) return false;
      _caughtUp = true;
      _open(cue, now);
      return true;
    }
    final at = _at;
    if (at != null && now.difference(at) < window && cue.rank >= _rank) return false;
    _open(cue, now);
    return true;
  }

  void _open(AlertCue cue, DateTime now) {
    _at = now;
    _rank = cue.rank;
  }
}

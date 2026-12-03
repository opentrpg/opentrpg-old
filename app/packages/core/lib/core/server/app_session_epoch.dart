import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppSessionEpoch extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final appSessionEpochProvider = NotifierProvider<AppSessionEpoch, int>(AppSessionEpoch.new);

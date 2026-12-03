import 'dart:async';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'table_scene.dart';

export 'table_scene.dart';

abstract interface class ProjectorOutput {
  Future<void> open();

  Future<void> show(TableScene scene);

  Future<void> refresh(TableScene scene);

  Future<void> reframe(Rect view);

  Future<void> pause(bool paused);

  Future<void> close();

  Stream<void> get closed;
}

final projectorOutputProvider = Provider<ProjectorOutput?>((ref) => null);

class TableProjectorState {
  const TableProjectorState({this.open = false, this.live, this.paused = false});

  final bool open;

  final TableScene? live;

  final bool paused;

  bool shows(String signature) => open && !paused && live?.signature == signature;

  TableProjectorState copyWith({
    bool? open,
    TableScene? live,
    bool clearLive = false,
    bool? paused,
  }) => TableProjectorState(
    open: open ?? this.open,
    live: clearLive ? null : (live ?? this.live),
    paused: paused ?? this.paused,
  );
}

class TableProjectorController extends Notifier<TableProjectorState> {
  StreamSubscription<void>? _closed;

  ProjectorOutput? get _output => ref.read(projectorOutputProvider);

  @override
  TableProjectorState build() {
    final output = ref.watch(projectorOutputProvider);
    unawaited(_closed?.cancel());
    _closed = output?.closed.listen((_) => state = const TableProjectorState());
    ref.onDispose(() => unawaited(_closed?.cancel()));
    return const TableProjectorState();
  }

  bool get available => _output != null;

  Future<void> open() async {
    final output = _output;
    if (output == null || state.open) return;
    await output.open();
    state = const TableProjectorState(open: true);
  }

  Future<void> bringToTable(TableScene scene) async {
    final output = _output;
    if (output == null) return;
    if (!state.open) await open();
    await output.show(scene);
    if (state.paused) await output.pause(false);
    state = TableProjectorState(open: true, live: scene);
  }

  Future<void> refresh(TableScene scene) async {
    final output = _output;
    final live = state.live;
    if (output == null || !state.open || live == null || live.mapId != scene.mapId) return;
    await output.refresh(scene);
    state = state.copyWith(live: scene);
  }

  Future<void> reframe(String mapId, Rect view) async {
    final output = _output;
    final live = state.live;
    if (output == null || !state.open || live == null || live.mapId != mapId || live.view == view) {
      return;
    }
    state = state.copyWith(live: live.withView(view));
    await output.reframe(view);
  }

  Future<void> togglePause() async {
    final output = _output;
    if (output == null || !state.open) return;
    final paused = !state.paused;
    await output.pause(paused);
    state = state.copyWith(paused: paused);
  }

  Future<void> close() async {
    final output = _output;
    if (output == null || !state.open) return;
    await output.close();
    state = const TableProjectorState();
  }
}

final tableProjectorProvider = NotifierProvider<TableProjectorController, TableProjectorState>(
  TableProjectorController.new,
);

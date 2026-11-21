import 'dart:async';
import 'dart:convert';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/features/settings/data/appearance_controller.dart';

import 'projector_app.dart';

/// The table as a second window with an engine of its own
/// (desktop_multi_window). It is created the first time it is opened, with
/// its waiting screen, and only receives what "Llevar a la mesa" sends
/// ([show]), as bytes: it needs neither the network nor the session.
class MultiWindowProjectorOutput implements ProjectorOutput {
  MultiWindowProjectorOutput(this._ref);

  final Ref _ref;
  WindowController? _window;
  final _closed = StreamController<void>.broadcast();
  StreamSubscription<void>? _changes;

  static const _channel = WindowMethodChannel(ProjectorApp.channel);

  @override
  Stream<void> get closed => _closed.stream;

  @override
  Future<void> open() async {
    final window = _window;
    if (window != null) {
      await _channel.invokeMethod<void>('reset');
      await window.show();
      return;
    }
    final palette = _ref.read(appearanceProvider).palette.name;
    final created = await WindowController.create(
      WindowConfiguration(
        hiddenAtLaunch: true,
        arguments: jsonEncode({'window': ProjectorApp.windowKind, 'palette': palette}),
      ),
    );
    _window = created;
    await created.show();
    // Closed from its title bar: the DM's window says the table is off.
    _changes ??= onWindowsChanged.listen((_) => unawaited(_checkStillOpen()));
  }

  Future<void> _checkStillOpen() async {
    final id = _window?.windowId;
    if (id == null) return;
    final all = await WindowController.getAll();
    if (!all.any((w) => w.windowId == id)) {
      _window = null;
      _closed.add(null);
    }
  }

  @override
  Future<void> show(TableScene scene) => _channel.invokeMethod<void>('scene', scene.toMap());

  @override
  Future<void> pause(bool paused) => _channel.invokeMethod<void>('pause', paused);

  @override
  Future<void> close() async {
    final window = _window;
    if (window == null) return;
    await _channel.invokeMethod<void>('reset');
    await window.hide();
  }
}

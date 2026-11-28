import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'dart:ui' show Rect;

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/config/app_config.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/features/settings/data/appearance_controller.dart';

import 'projector_app.dart';

/// The table as a second window with an engine of its own
/// (desktop_multi_window). It is created the first time it is opened, with
/// its waiting screen, and only receives what "Llevar a la mesa" sends
/// ([show]) and the live content of that map ([refresh]), as bytes: it needs
/// neither the network nor the session. On KWin (and its forks) it is sent to
/// a screen other than the DM's and put in full screen ([placeTableWindow]).
class MultiWindowProjectorOutput implements ProjectorOutput {
  MultiWindowProjectorOutput(this._ref, {this.placeWindow = placeTableWindow});

  final Ref _ref;

  /// Moves the table to the other screen; replaced in tests.
  final Future<void> Function() placeWindow;

  WindowController? _window;
  final _closed = StreamController<void>.broadcast();
  StreamSubscription<void>? _changes;

  static const _channel = WindowMethodChannel(ProjectorApp.channel);

  /// How long a new table window may take to start listening.
  static const _startTimeout = Duration(seconds: 8);

  @override
  Stream<void> get closed => _closed.stream;

  @override
  Future<void> open() async {
    final window = _window;
    if (window != null) {
      await _invoke('reset');
      await window.show();
      unawaited(placeWindow());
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
    // Ready when its channel answers: then it has its title too, which is how
    // the compositor finds it.
    await _invoke('reset');
    unawaited(placeWindow());
  }

  /// Sends [method] to the table. A table window just created needs a moment
  /// to register its channel ("unknown registered channel"): the message is
  /// retried until it listens.
  Future<void> _invoke(String method, [Object? arguments]) async {
    final deadline = DateTime.now().add(_startTimeout);
    while (true) {
      try {
        await _channel.invokeMethod<void>(method, arguments);
        return;
      } on WindowChannelException {
        if (DateTime.now().isAfter(deadline)) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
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
  Future<void> show(TableScene scene) => _invoke('scene', scene.toMap());

  @override
  Future<void> refresh(TableScene scene) => _invoke('content', scene.contentMap());

  @override
  Future<void> reframe(Rect view) =>
      _invoke('view', [view.left, view.top, view.right, view.bottom]);

  @override
  Future<void> pause(bool paused) => _invoke('pause', paused);

  @override
  Future<void> close() async {
    final window = _window;
    if (window == null) return;
    await _invoke('reset');
    await window.hide();
  }
}

/// Title of the table window, set by [ProjectorApp]; the compositor finds it
/// by this caption.
String get tableWindowTitle => '${AppConfig.appName} · Mesa';

/// Only the compositor can move a window to another screen (neither Flutter
/// nor Wayland let an app pick one). On KWin and its forks a script goes in
/// through D-Bus: it finds the table by its title, sends it to a screen other
/// than the DM's window and puts it in full screen. With a single screen it
/// does nothing, so it never covers the DM. Elsewhere the call fails silently
/// and the window stays where the system put it.
Future<void> placeTableWindow() async {
  if (!Platform.isLinux) return;
  final script =
      '''
(function () {
  const windows = workspace.windowList();
  const main = windows.find(w => w.caption === ${jsonEncode(AppConfig.appName)});
  const table = windows.find(w => w.caption === ${jsonEncode(tableWindowTitle)});
  if (!table) return;
  const here = main ? main.output : workspace.activeScreen;
  const other = workspace.screens.find(s => s !== here);
  if (!other) return;
  workspace.sendClientToScreen(table, other);
  table.fullScreen = true;
})();
''';
  File? file;
  try {
    file = File('${Directory.systemTemp.path}/opentrpg-mesa-$pid.js');
    await file.writeAsString(script);
    Future<bool> call(List<String> args) async {
      final result = await Process.run('busctl', [
        '--user',
        'call',
        'org.kde.KWin',
        '/Scripting',
        'org.kde.kwin.Scripting',
        ...args,
      ]);
      return result.exitCode == 0;
    }

    if (await call(['loadScript', 's', file.path])) {
      await call(['start']);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await call(['unloadScript', 's', file.path]);
    }
  } on Object catch (error) {
    debugPrint('OpenTRPG: the table could not be moved to another screen ($error).');
  } finally {
    try {
      await file?.delete();
    } on Object {
      // Already gone.
    }
  }
}

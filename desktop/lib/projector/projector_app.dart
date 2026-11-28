import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opentrpg_core/core/config/app_config.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/maps/ui/table_scene_view.dart';

/// The window of the table (TV or projector). It shows its waiting screen
/// until the DM brings a scene with "Llevar a la mesa": it has no network, no
/// session and no way to load anything by itself. Always dark (the room is),
/// in the set of the DM. F11 toggles full screen; Escape leaves it.
class ProjectorApp extends StatelessWidget {
  const ProjectorApp({super.key, this.palette});

  /// The `window` argument of this window.
  static const windowKind = 'table';

  /// Channel between the DM's window and this one.
  static const channel = 'opentrpg/table';

  /// Key of the DM's set (`AppPalette.name`).
  final String? palette;

  @override
  Widget build(BuildContext context) {
    final set = AppPalette.values.where((p) => p.name == palette).firstOrNull ?? AppPalette.ember;
    return MaterialApp(
      title: '${AppConfig.appName} · Mesa',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(palette: set),
      home: const ProjectorScreen(),
    );
  }
}

/// What the table shows: the last scene received, or the waiting screen.
class ProjectorScreen extends StatefulWidget {
  const ProjectorScreen({super.key, this.listen = true});

  /// False in tests: no window channel.
  final bool listen;

  @override
  State<ProjectorScreen> createState() => ProjectorScreenState();
}

class ProjectorScreenState extends State<ProjectorScreen> {
  static const _window = MethodChannel('opentrpg/window');

  TableScene? _scene;
  bool _paused = false;
  bool _fullScreen = false;

  @override
  void initState() {
    super.initState();
    if (widget.listen) {
      // Unidirectional: the DM's window only sends, so it never joins a pair.
      // (Bidirectional, the default, only lets two registered windows talk.)
      const WindowMethodChannel(
        ProjectorApp.channel,
        mode: ChannelMode.unidirectional,
      ).setMethodCallHandler(handle);
      _window.invokeMethod<void>('setTitle', '${AppConfig.appName} · Mesa').ignore();
    }
  }

  /// A message of the DM's window: a scene, a pause or a reset.
  Future<void> handle(MethodCall call) async {
    switch (call.method) {
      case 'scene':
        setState(() => _scene = TableScene.fromMap(call.arguments as Map<Object?, Object?>));
      case 'content':
        final scene = _scene;
        if (scene == null) return;
        final map = call.arguments as Map<Object?, Object?>;
        setState(
          () => _scene = scene.withContent(
            fog: map['fog'] as Uint8List?,
            pins: [
              for (final pin in (map['pins'] as List? ?? const []))
                TableScenePin.fromMap(pin as Map<Object?, Object?>),
            ],
            signature: map['signature'] as String? ?? '',
          ),
        );
      case 'view':
        final scene = _scene;
        final view = (call.arguments as List).cast<num>();
        if (scene == null || view.length != 4) return;
        setState(
          () => _scene = scene.withView(
            Rect.fromLTRB(
              view[0].toDouble(),
              view[1].toDouble(),
              view[2].toDouble(),
              view[3].toDouble(),
            ),
          ),
        );
      case 'pause':
        setState(() => _paused = call.arguments == true);
      case 'reset':
        setState(() {
          _scene = null;
          _paused = false;
        });
    }
  }

  Future<void> _setFullScreen(bool on) async {
    setState(() => _fullScreen = on);
    try {
      await _window.invokeMethod<void>('setFullScreen', on);
    } on MissingPluginException {
      // Not on the desktop runner (tests): the flag is enough.
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final waiting = _scene == null || _paused;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.f11): () => _setFullScreen(!_fullScreen),
        const SingleActivator(LogicalKeyboardKey.escape): () => _setFullScreen(false),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: tokens.obsidian,
          body: Stack(
            children: [
              Positioned.fill(
                child: TableSceneView(scene: _scene, paused: _paused),
              ),
              if (!_fullScreen && waiting)
                Positioned(
                  left: 16,
                  bottom: 16,
                  child: Text(
                    'Lleva esta ventana a la TV y pulsa F11 para verla a pantalla completa.',
                    key: const Key('table-hint'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

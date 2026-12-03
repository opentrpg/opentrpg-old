import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';

typedef ProjectorImage = ({String path, String name});

const projectorImagePrefix = 'image:';

class SceneBeforeImage extends Notifier<TableScene?> {
  @override
  TableScene? build() => null;

  void remember(TableScene? scene) => state = scene;
}

final sceneBeforeImageProvider = NotifierProvider<SceneBeforeImage, TableScene?>(
  SceneBeforeImage.new,
);

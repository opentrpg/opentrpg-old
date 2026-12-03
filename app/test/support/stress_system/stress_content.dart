import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:opentrpg_core/core/content/content_visibility.dart';
import 'package:opentrpg_core/core/files/files_repository.dart';
import 'package:opentrpg_core/features/library/data/library_repository.dart';
import 'package:opentrpg_core/features/library/data/library_storage.dart';
import 'package:opentrpg_core/features/lore/data/lore_repository.dart';
import 'package:opentrpg_core/features/lore/data/models.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';
import 'package:opentrpg_core/features/sessions/data/models.dart';

import '../../helpers/content_fakes.dart';
import '../../helpers/session_fakes.dart';

const stressLoreMarkdown = '# The Docks\n\nA **foggy** harbour where the crew hides.\n\n- Pier 9';

List<Override> stressContentOverrides({bool isDm = false}) {
  final storage = FakeLibraryStorage();
  return [
    loreRepositoryProvider.overrideWithValue(
      FakeLoreRepository(
        isDm: isDm,
        entries: [
          makeLore(title: 'The Docks'),
          makeLore(id: 'l2', title: 'Old Maggie', category: LoreCategory.npc),
          makeLore(id: 'l3', title: 'The Boss', visibility: ContentVisibility.dmOnly),
        ],
        content: {'l1': stressLoreMarkdown},
      ),
    ),
    mapsRepositoryProvider.overrideWithValue(
      FakeMapsRepository(
        isDm: isDm,
        maps: [
          makeMap(
            name: 'Harbour',
            pins: [makePin(title: 'Pier 9')],
          ),
          makeMap(id: 'm2', name: 'Warehouse'),
        ],
      ),
    ),
    libraryRepositoryProvider.overrideWithValue(
      FakeLibraryRepository(
        documents: [makeDocument(title: 'Crew handbook')],
        recommended: const ['d1'],
      ),
    ),
    libraryStorageProvider.overrideWithValue(storage),
    filesRepositoryProvider.overrideWithValue(FakeFilesRepository(storage: storage)),
    fakeImageLoaderOverride(),
  ];
}

FakeSessionsRepository stressSessions() => FakeSessionsRepository(
  sessions: [
    makeSession(
      title: 'The Heist',
      campaignName: 'Night Shift',
      startsAt: DateTime.utc(2026, 9, 6, 18),
      status: SessionStatus.done,
      summary: 'The crew **cracked** the vault.',
    ),
    makeSession(
      id: 's2',
      number: 2,
      title: 'Aftermath',
      campaignName: 'Night Shift',
      startsAt: DateTime.utc(2026, 10, 10, 18),
    ),
  ],
);

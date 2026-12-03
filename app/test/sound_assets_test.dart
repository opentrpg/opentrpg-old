import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const soundCues = [
  'level-up',
  'rest',
  'message',
  'request',
  'approved',
  'rejected',
  'turn',
  'shop',
  'activation',
  'dice',
  'spend',
  'recover',
  'damage',
  'heal',
  'down',
  'concentration',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every sound cue is a bundled Opus asset', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final sounds = manifest.listAssets().where((a) => a.startsWith('assets/sounds/'));
    expect(
      sounds.where((a) => a.endsWith('.opus')).toSet(),
      {for (final cue in soundCues) 'assets/sounds/$cue.opus'},
    );
    for (final cue in soundCues) {
      final data = await rootBundle.load('assets/sounds/$cue.opus');
      expect(data.getUint32(0), 0x4F676753, reason: cue);
    }
  });

  test('the sounds licence declares them as original work', () async {
    final text = await rootBundle.loadString('assets/licenses/SOUNDS.txt');
    expect(text, contains('original work of this project'));
    expect(text, contains('tool/sounds/synth.py'));
  });
}

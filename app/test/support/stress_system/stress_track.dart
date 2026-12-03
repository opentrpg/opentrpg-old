import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/characters/models.dart';

const stressMax = 6;

int stressOf(Map<String, dynamic> raw) => switch (raw['stress']) {
  final num value => value.toInt().clamp(0, stressMax),
  _ => 0,
};

class StressTrack extends StatelessWidget {
  const StressTrack({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final stress = stressOf(character.raw);
    return Padding(
      key: const Key('stress-track'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Stress $stress / $stressMax'),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var box = 1; box <= stressMax; box++)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(
                    box <= stress ? Icons.check_box : Icons.check_box_outline_blank,
                    key: Key('stress-box-$box'),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

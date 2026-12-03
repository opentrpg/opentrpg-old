Map<String, dynamic> makeOriginChoiceJson({
  String key = 'race.skills',
  String name = 'Habilidades (raza)',
  String kind = 'Skill',
  String source = 'race',
  int choose = 1,
  int? required,
  int? amount,
  bool freeText = false,
  String note = '',
  List<Map<String, dynamic>>? options,
  List<Map<String, dynamic>> selected = const [],
  String? classIndex,
  int? level,
  String? setId,
  Map<String, String>? requires,
  String? warning,
}) => {
  'key': key,
  'name': name,
  'kind': kind,
  'source': source,
  'choose': choose,
  'required': required ?? choose,
  'amount': ?amount,
  'freeText': freeText,
  'note': note,
  'options':
      options ??
      [
        {'index': 'insight', 'name': 'Perspicacia', 'eligible': true, 'description': <String>[]},
        {'index': 'perception', 'name': 'Percepción', 'eligible': true, 'description': <String>[]},
      ],
  'selected': selected,
  'classIndex': ?classIndex,
  'level': ?level,
  'setId': ?setId,
  'requires': ?requires,
  'warning': ?warning,
};

Map<String, dynamic> makeOriginChoicesJson(
  List<Map<String, dynamic>> choices, {
  String characterId = 'new1',
  bool complete = false,
}) => {'characterId': characterId, 'complete': complete, 'choices': choices};

Map<String, dynamic> makePreparationSpellJson(
  String index,
  String name, {
  int level = 1,
  String category = 'Utility',
  String school = 'Evocation',
}) => {
  'index': index,
  'name': name,
  'level': level,
  'school': school,
  'category': category,
  'concentration': false,
  'ritual': false,
  'castingTime': '1 action',
  'source': 'srd',
};

Map<String, dynamic> makePreparationJson({
  bool pending = true,
  String? reason = 'LongRest',
  bool canKeep = true,
  String? keepProblem,
  String classIndex = 'cleric',
  String className = 'Cleric',
  int max = 2,
  List<String> prepared = const [],
  List<Map<String, dynamic>>? candidates,
  List<Map<String, dynamic>> alwaysPrepared = const [],
}) => {
  'pending': pending,
  'reason': reason,
  'canKeep': canKeep,
  'keepProblem': keepProblem,
  'classes': [
    {
      'classIndex': classIndex,
      'className': className,
      'max': max,
      'maxSpellLevel': 1,
      'alwaysPrepared': alwaysPrepared,
      'prepared': prepared,
      'candidates':
          candidates ??
          [
            makePreparationSpellJson('cure-wounds', 'Cure Wounds', category: 'Healing'),
            makePreparationSpellJson('bless', 'Bless', category: 'Buff'),
            makePreparationSpellJson('guiding-bolt', 'Guiding Bolt', category: 'Damage'),
            makePreparationSpellJson('shield-of-faith', 'Shield of Faith', category: 'Defense'),
          ],
    },
  ],
};

Map<String, dynamic> makeBreakdownJson(List<(String, String, int)> parts) => {
  'total': parts.fold<int>(0, (sum, p) => sum + p.$3),
  'parts': [
    for (final (source, label, value) in parts) {'source': source, 'label': label, 'value': value},
  ],
};

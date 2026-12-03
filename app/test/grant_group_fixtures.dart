const acolyteChoicesJson = <String, dynamic>{
  'abilityBonuses': null,
  'skills': [
    {
      'key': 'base',
      'label': null,
      'fixed': [
        {'index': 'insight', 'name': 'Insight'},
        {'index': 'religion', 'name': 'Religion'},
      ],
      'choose': 0,
      'from': [],
      'fromCategory': null,
    },
  ],
  'languages': [
    {'key': 'base', 'label': null, 'fixed': [], 'choose': 2, 'from': [], 'fromCategory': null},
  ],
  'tools': [],
  'cantrip': null,
  'feats': null,
  'traitOptions': [],
};

const dwarfChoicesJson = <String, dynamic>{
  'abilityBonuses': null,
  'skills': [],
  'languages': [],
  'tools': [
    {
      'key': 'tool-proficiency',
      'label': null,
      'fixed': [],
      'choose': 1,
      'from': [
        {'index': 'smiths-tools', 'name': "Smith's Tools"},
        {'index': 'brewers-supplies', 'name': "Brewer's Supplies"},
        {'index': 'masons-tools', 'name': "Mason's Tools"},
      ],
      'fromCategory': null,
    },
  ],
  'cantrip': null,
  'feats': null,
  'traitOptions': [],
};

Map<String, dynamic> groupJson(
  String key, {
  int choose = 0,
  List<String> from = const [],
  List<String> fixed = const [],
}) {
  ({String index, String name}) ref(String v) => (index: v, name: v);
  return {
    ...(acolyteChoicesJson['languages'] as List).first as Map<String, dynamic>,
    'key': key,
    'choose': choose,
    'from': [
      for (final r in from.map(ref)) {'index': r.index, 'name': r.name},
    ],
    'fixed': [
      for (final r in fixed.map(ref)) {'index': r.index, 'name': r.name},
    ],
  };
}

Map<String, dynamic> choicesJson({
  List<Map<String, dynamic>> skills = const [],
  List<Map<String, dynamic>> languages = const [],
  List<Map<String, dynamic>> tools = const [],
}) => {...acolyteChoicesJson, 'skills': skills, 'languages': languages, 'tools': tools};

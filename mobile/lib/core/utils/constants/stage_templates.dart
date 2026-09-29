/// Property types and the default stage lists for each.
///
/// These used to be two seeded tables per organization. They live here now so
/// adding a type or a stage is a code change, not a migration.
///
/// Stage names are translation keys: `stage_construction`, `stage_plumbing`...
class StageTemplates {
  const StageTemplates._();

  static const propertyTypes = <String>[
    'apartment',
    'house',
    'building',
    'villa',
    'farm',
    'shop',
    'land',
  ];

  static const _apartment = <String>[
    'construction',
    'plumbing',
    'electrical',
    'painting',
    'flooring',
    'finishing',
  ];

  static const _villa = <String>[
    'construction',
    'preparation',
    'plumbing',
    'electrical',
    'hvac',
    'painting',
    'flooring',
    'furniture',
    'finishing',
  ];

  static const _shop = <String>[
    'preparation',
    'electrical',
    'painting',
    'finishing',
  ];

  static const templates = <String, List<String>>{
    'residential_apartment': _apartment,
    'villa': _villa,
    'shop': _shop,
  };

  /// The template that fits a property type, used as the default selection.
  static String defaultTemplateFor(String type) => switch (type) {
        'villa' || 'house' => 'villa',
        'shop' => 'shop',
        _ => 'residential_apartment',
      };

  /// Shape `create_property` expects: `[{'name': ..., 'order': ...}]`.
  static List<Map<String, dynamic>> stagesFor(String? templateKey) {
    final names = templates[templateKey] ?? _apartment;
    return [
      for (var i = 0; i < names.length; i++)
        {'name': names[i], 'order': i + 1},
    ];
  }
}

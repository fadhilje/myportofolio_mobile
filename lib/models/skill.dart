/// Skill entry, field-nya sama dengan model Skills di Django.
/// Belum ada API-nya, jadi disimpan lokal dulu.
class Skill {
  const Skill({
    required this.name,
    required this.category,
    this.proficiency = 50,
  });

  /// Sama persis dengan Skills.SKILL_CHOICE di Django (value -> label).
  static const Map<String, String> categories = {
    'language': 'Programming Language',
    'tools': 'Tools',
    'soft': 'Soft Skills',
  };

  final String name;
  final int proficiency;
  final String category;

  String get categoryDisplay => categories[category] ?? category;
}

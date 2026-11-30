import 'package:json_annotation/json_annotation.dart';

part 'skill.g.dart';

/// Skill entry synchronized with SkillSerializer in Django.
@JsonSerializable(fieldRename: FieldRename.snake)
class Skill {
  const Skill({
    required this.name,
    required this.category,
    this.proficiency = 50,
    this.id,
    this.categoryDisplay = '',
  });

  factory Skill.fromJson(Map<String, dynamic> json) => _$SkillFromJson(json);

  /// Sama persis dengan Skills.SKILL_CHOICE di Django (value -> label).
  static const Map<String, String> categories = {
    'language': 'Programming Language',
    'tools': 'Tools',
    'soft': 'Soft Skills',
  };

  // Read-only fields set by the server, never sent on POST.
  @JsonKey(includeToJson: false)
  final String? id;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String categoryDisplay;

  final String name;
  @JsonKey(defaultValue: 50)
  final int proficiency;
  final String category;

  String get categoryLabel => categoryDisplay.isNotEmpty
      ? categoryDisplay
      : (categories[category] ?? category);

  Map<String, dynamic> toJson() => _$SkillToJson(this);
}

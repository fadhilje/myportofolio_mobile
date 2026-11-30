import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Experience entry synchronized with ExperienceSerializer in Django.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    required this.description,
    this.category = 'full-time',
    this.thumbnail,
    this.endedAt,
    this.id,
    this.categoryDisplay = '',
    this.startedAt,
    this.isOngoing = true,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  /// Choices from Experience.EXPERIENCE_CHOICES in Django (value -> label).
  static const Map<String, String> categories = {
    'internship': 'Internship',
    'research': 'Research',
    'volunteer': 'Volunteer',
    'part-time': 'Part-Time',
    'full-time': 'Full-Time',
    'freelance': 'Freelance',
  };

  // Read-only fields set by the server, never sent on POST.
  @JsonKey(includeToJson: false)
  final String? id;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String categoryDisplay;
  @JsonKey(includeToJson: false)
  final DateTime? startedAt;
  @JsonKey(includeToJson: false, defaultValue: true)
  final bool isOngoing;

  final String title;
  final String description;
  @JsonKey(defaultValue: 'full-time')
  final String category;
  final String? thumbnail;
  final DateTime? endedAt;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}

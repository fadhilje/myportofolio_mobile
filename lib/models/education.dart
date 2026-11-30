import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

/// Django DateField memakai format "YYYY-MM-DD" (tanpa jam).
class DateOnlyConverter implements JsonConverter<DateTime, String> {
  const DateOnlyConverter();

  @override
  DateTime fromJson(String json) => DateTime.parse(json);

  @override
  String toJson(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

/// Education entry synchronized with EducationSerializer in Django.
@JsonSerializable(fieldRename: FieldRename.snake)
@DateOnlyConverter()
class Education {
  const Education({
    required this.institution,
    required this.level,
    required this.major,
    required this.startDate,
    required this.gpa,
    this.endDate,
    this.activities = '',
    this.id,
    this.levelDisplay = '',
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  /// Sama dengan Education.LEVEL_CHOICES di Django.
  static const List<String> levels = ['SMA/SMK', 'D3', 'D4', 'S1', 'S2', 'S3'];

  // Read-only fields set by the server, never sent on POST.
  @JsonKey(includeToJson: false)
  final String? id;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String levelDisplay;

  final String institution;
  final String level;
  final String major;
  final DateTime startDate;

  /// null berarti masih berlangsung.
  final DateTime? endDate;
  final String gpa;
  @JsonKey(defaultValue: '')
  final String activities;

  bool get isOngoing => endDate == null;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}

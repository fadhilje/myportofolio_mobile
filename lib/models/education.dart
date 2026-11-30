/// Education entry. Belum ada API-nya di Django, jadi disimpan lokal dulu.
class Education {
  const Education({
    required this.institution,
    required this.level,
    required this.major,
    required this.startDate,
    required this.gpa,
    this.endDate,
    this.activities = '',
  });

  final String institution;
  final String level;
  final String major;
  final DateTime startDate;

  /// null berarti masih berlangsung.
  final DateTime? endDate;
  final String gpa;
  final String activities;

  bool get isOngoing => endDate == null;
}

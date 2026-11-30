import 'package:flutter/foundation.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/models/skill.dart';

/// Penyimpanan sementara (in-memory) untuk Education dan Skill selama
/// Django belum punya API untuk keduanya. Data hilang saat aplikasi ditutup.
class LocalStore extends ChangeNotifier {
  final List<Education> _educations = [];
  final List<Skill> _skills = [];

  List<Education> get educations => List.unmodifiable(_educations);
  List<Skill> get skills => List.unmodifiable(_skills);

  void addEducation(Education education) {
    _educations.add(education);
    notifyListeners();
  }

  void addSkill(Skill skill) {
    _skills.add(skill);
    notifyListeners();
  }
}

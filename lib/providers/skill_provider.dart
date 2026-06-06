import 'package:flutter/material.dart';
import '../models/skill.dart';
import '../services/skill_service.dart';

class SkillProvider extends ChangeNotifier {
  List<Skill> _skills = [];
  List<Skill> _mySkills = [];
  bool _isLoading = false;
  String? _error;

  List<Skill> get skills => _skills;
  List<Skill> get mySkills => _mySkills;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSkills() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _skills = await SkillService.getSkills();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMySkills() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _mySkills = await SkillService.getMySkills();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createSkill({
    required String name,
    required String description,
    required String experience,
    required String exchange,
  }) async {
    try {
      final skill = await SkillService.createSkill(
        name: name,
        description: description,
        experience: experience,
        exchange: exchange,
      );
      _mySkills.insert(0, skill);
      _skills.insert(0, skill);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSkill({
    required int id,
    required String name,
    required String description,
    required String experience,
    required String exchange,
  }) async {
    try {
      final updated = await SkillService.updateSkill(
        id: id,
        name: name,
        description: description,
        experience: experience,
        exchange: exchange,
      );
      final myIdx = _mySkills.indexWhere((s) => s.id == id);
      if (myIdx != -1) _mySkills[myIdx] = updated;
      final allIdx = _skills.indexWhere((s) => s.id == id);
      if (allIdx != -1) _skills[allIdx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSkill(int id) async {
    try {
      await SkillService.deleteSkill(id);
      _mySkills.removeWhere((s) => s.id == id);
      _skills.removeWhere((s) => s.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

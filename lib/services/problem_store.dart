import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/problem.dart';

/// Keeps the list of problems and saves it on the phone.
/// Screens listen to this object and rebuild when it changes.
class ProblemStore extends ChangeNotifier {
  static const _key = 'problems_v1';

  final List<Problem> _problems = [];

  List<Problem> get problems => List.unmodifiable(_problems);
  int get solvedCount => _problems.where((p) => p.solved).length;
  int get openCount => _problems.length - solvedCount;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _problems
        ..clear()
        ..addAll(list.map((e) => Problem.fromJson(e as Map<String, dynamic>)));
    } catch (_) {
      // If saved data is damaged, start with an empty list.
      _problems.clear();
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(_problems.map((p) => p.toJson()).toList()),
    );
  }

  Future<void> add(Problem problem) async {
    _problems.insert(0, problem);
    notifyListeners();
    await _save();
  }

  /// Call this after changing a problem (for example ticking a step).
  Future<void> update() async {
    notifyListeners();
    await _save();
  }

  Future<void> remove(String id) async {
    _problems.removeWhere((p) => p.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> insertAt(int index, Problem problem) async {
    _problems.insert(index.clamp(0, _problems.length), problem);
    notifyListeners();
    await _save();
  }
}

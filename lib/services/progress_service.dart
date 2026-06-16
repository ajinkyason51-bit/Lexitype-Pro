import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/progress_model.dart';

class ProgressService {
  static const String key = "typing_progress";

  static Future<void> saveResult(ProgressModel result) async {
    final prefs = await SharedPreferences.getInstance();

    final oldData = prefs.getStringList(key) ?? [];

    oldData.add(jsonEncode(result.toJson()));

    await prefs.setStringList(key, oldData);
  }

  static Future<List<ProgressModel>> getResults() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getStringList(key) ?? [];

    return data.map((e) {
      return ProgressModel.fromJson(jsonDecode(e));
    }).toList();
  }
}

import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/diary_entry.dart';

class DiaryService {
  late File _jsonFile;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _jsonFile = File('${dir.path}/diary_entries.json');
  }

  Future<List<DiaryEntry>> loadEntries() async {
    if (!(_jsonFile.existsSync())) {
      return [];
    }
    try {
      final content = await _jsonFile.readAsString();
      if (content.trim().isEmpty) return [];
      final List<dynamic> jsonList = json.decode(content);
      return jsonList.map((e) => DiaryEntry.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveEntries(List<DiaryEntry> entries) async {
    final jsonList = entries.map((e) => e.toJson()).toList();
    await _jsonFile.writeAsString(json.encode(jsonList));
  }
}

import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class EbookProgressService {
  static const String _fileName = 'ebook_progress.json';

  Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  Future<int?> loadProgress(String ebookId) async {
    try {
      final file = await _getFile();
      if (!await file.exists()) return null;
      final content = await file.readAsString();
      final data = jsonDecode(content) as Map<String, dynamic>;
      return data[ebookId] as int?;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProgress(String ebookId, int page) async {
    final file = await _getFile();
    Map<String, dynamic> data = {};
    if (await file.exists()) {
      final content = await file.readAsString();
      data = jsonDecode(content) as Map<String, dynamic>;
    }
    data[ebookId] = page;
    await file.writeAsString(jsonEncode(data));
  }
}

import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/event.dart';

class EventService {
  late File _jsonFile;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _jsonFile = File('${dir.path}/events.json');
  }

  Future<List<Event>> loadEvents() async {
    if (!(_jsonFile.existsSync())) {
      return [];
    }
    try {
      final content = await _jsonFile.readAsString();
      if (content.trim().isEmpty) return [];
      final List<dynamic> jsonList = json.decode(content);
      return jsonList.map((e) => Event.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveEvents(List<Event> events) async {
    final jsonList = events.map((e) => e.toJson()).toList();
    await _jsonFile.writeAsString(json.encode(jsonList));
  }
}

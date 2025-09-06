import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:project/models/shopping_item.dart';

class ShoppingListService {
  late File _jsonFile;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _jsonFile = File('${dir.path}/shopping_list.json');
  }

  Future<List<ShoppingItem>> loadItens() async {
    if (!(_jsonFile.existsSync())) {
      return [];
    }
    try {
      final content = await _jsonFile.readAsString();
      if (content.trim().isEmpty) return [];
      final List<dynamic> jsonList = json.decode(content);
      return jsonList.map((e) => ShoppingItem.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveItens(List<ShoppingItem> itens) async {
    final jsonList = itens.map((e) => e.toJson()).toList();
    await _jsonFile.writeAsString(json.encode(jsonList));
  }
}

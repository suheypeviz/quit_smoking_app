import 'dart:convert';
import 'package:flutter/services.dart';

class AssetLoader {
  Future<Map<String, dynamic>> loadJson(String path) async {
    final raw = await rootBundle.loadString(path);
    return jsonDecode(raw) as Map<String, dynamic>;
  }
}

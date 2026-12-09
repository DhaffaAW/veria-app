import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class LocalStorageService {
  LocalStorageService._();

  static Directory? _docDir;

  static Future<void> initialize() async {
    try {
      _docDir = await getApplicationDocumentsDirectory();
    } catch (e) {
      debugPrint('LocalStorageService init failed: $e');
    }
  }

  static Future<File?> _getFile(String filename) async {
    try {
      _docDir ??= await getApplicationDocumentsDirectory();
      return File('${_docDir!.path}/$filename');
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveString(String filename, String content) async {
    try {
      final file = await _getFile(filename);
      if (file != null) {
        await file.writeAsString(content, flush: true);
      }
    } catch (e) {
      debugPrint('Failed to save $filename: $e');
    }
  }

  static Future<String?> readString(String filename) async {
    try {
      final file = await _getFile(filename);
      if (file != null && await file.exists()) {
        return await file.readAsString();
      }
    } catch (e) {
      debugPrint('Failed to read $filename: $e');
    }
    return null;
  }

  static Future<void> saveJson(String filename, dynamic data) async {
    try {
      final encoded = jsonEncode(data);
      await saveString(filename, encoded);
    } catch (e) {
      debugPrint('Failed to saveJson $filename: $e');
    }
  }

  static Future<dynamic> readJson(String filename) async {
    try {
      final str = await readString(filename);
      if (str != null && str.isNotEmpty) {
        return jsonDecode(str);
      }
    } catch (e) {
      debugPrint('Failed to readJson $filename: $e');
    }
    return null;
  }
}


import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/form_data.dart';

class StorageService {
  static const String _formDataKey = 'pump_form_data';

  static Future<void> saveFormData(FormData formData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonData = formData.toJson();
      final jsonString = json.encode(jsonData);
      await prefs.setString(_formDataKey, jsonString);
    } catch (e) {
      print('Error saving form data: $e');
    }
  }

  static Future<FormData> loadFormData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_formDataKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final jsonData = json.decode(jsonString) as Map<String, dynamic>;
        return FormData.fromJson(jsonData);
      }
    } catch (e) {
      print('Error loading form data: $e');
    }
    return FormData(); // Return empty form data if nothing is saved
  }

  static Future<void> clearFormData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_formDataKey);
    } catch (e) {
      print('Error clearing form data: $e');
    }
  }
}
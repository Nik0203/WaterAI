// lib/api/fetch_pending_pumps_api.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PendingPumpApi {
  static const String baseUrl =
      "https://phmc.bitbison.in/appadapter_installer.asmx";

  static Future<List<dynamic>> getPendingPumps() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('accessToken') ?? "";

      final uri = Uri.parse("$baseUrl/GetTestPendingPumps");


      final res = await http.get(
        uri,
        headers: {
          "Authentication": token,   // ✅ MUST MATCH POSTMAN
          "Accept": "application/json",
        },
      );



      if (res.statusCode == 200) {
        final decoded = json.decode(res.body);
        final pumps = decoded['Pumps'] as List?;

        return pumps ?? [];
      } else {
        throw Exception("Server error ${res.statusCode}");
      }
    } catch (e) {
      rethrow;
    }
  }
}

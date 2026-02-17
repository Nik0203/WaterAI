import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/form_data.dart';
import '../models/pump_info.dart';

class PumpApi {
  static const String baseUrl =
      "https://phmc.bitbison.in/appadapter_installer.asmx";


  static Future<PumpInfo?> searchPump(String searchText) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? "";

    final url = Uri.parse("$baseUrl/searchPump");


    try {
      final res = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authentication": token,
        },
        body: json.encode({
          "PumpId": "",
          "SearchText": searchText,
        }),
      );

      if (res.statusCode != 200) return null;

      final decoded = json.decode(res.body);

      final pumps = decoded["Pumps"] as List?;
      if (pumps == null || pumps.isEmpty) {
        return null;
      }

      PumpInfo pump = PumpInfo.fromJson(pumps[0]);


      return pump;

    } catch (e) {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getDeviceConfig(int deviceId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? "";

    final url = Uri.parse("$baseUrl/getDeviceConfiguration?DeviceId=$deviceId");


    try {
      final res = await http.get(
        url,
        headers: {
          "Authentication": token,            // ✅ MUST match Postman
          "Accept": "application/json",      // optional but good
        },
      );



      if (res.statusCode != 200) return null;

      final decoded = json.decode(res.body);


      return decoded;

    } catch (e) {
      return null;
    }
  }


  // ----------- STATIC AUTH HEADERS -----------
  static Future<Map<String, String>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? "";

    return {
      "Accept": "*/*",
      "Authentication": token,
      "Content-Type": "application/json",
    };
  }

  // ----------- STATIC CHECKLIST API -----------
  static Future<bool> submitChecklist({
    required int deviceId,
    required String technicianName,
    required FormData data,
  }) async {
    final headers = await _authHeaders();

    final payload = {
      "DeviceId": deviceId,
      "TechnicianName": technicianName,
      "Checklist": {
        "SimActivated": data.simActivated,
        "AntennaConnected": data.antennaConnected,
        "WiringCorrect": data.wiringCorrect,
        "TheftSensor": data.theftSensor,
        "RelayWorking": data.relayWorking,
        "BatterySwitchOn": data.batteryOn,
        "PFCheck": data.pfCheck,
        "DischargeVerified": data.dischargeVerified,
        "RemoteControlWorking": data.remoteWorking,
        "GeoPhotosCaptured": data.geoPhotosCaptured,
        "ReportingSubmitted": data.reportingSubmitted,
      }
    };

    final res = await http.post(
      Uri.parse("$baseUrl/submitChecklist"),
      headers: headers,
      body: jsonEncode(payload),
    );

    print("SUBMIT CHECKLIST STATUS: ${res.statusCode}");
    print("BODY: ${res.body}");

    return res.statusCode == 200;
  }


  // ================= SEND COMMAND TO PUMP =================
  static Future<bool> sendPumpCommand({
    required int pumpId,
    required String value,    // "On" or "Off"
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('accessToken') ?? "";

      final url = Uri.parse(
        "$baseUrl/sendCommandToPump?PumpId=$pumpId&Command=PumpAction&Value=$value",
      );



      final res = await http.get(
        url,
        headers: {
          "Authentication": token,
          "Accept": "application/json"
        },
      );


      return res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }



  static Future<bool> sendFieldCommand({
    required int pumpId,
    required String command,
    required dynamic value,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? "";

    final url = Uri.parse(
      "$baseUrl/sendCommandToPump?PumpId=$pumpId&Command=$command&Value=$value",
    );


    try {
      final res = await http.get(
        url,
        headers: {
          "Authentication": token,
          "Accept": "*/*",
        },
      );



      return res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<List<dynamic>?> fetchInstallationChecklist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
       final token = prefs.getString("accessToken");

      if (baseUrl == null || token == null) return null;

      final url = Uri.parse("$baseUrl/GetInstallationCheckList");

      final response = await http.post(
        url,
        headers: {
          "Authentication": token,
          "Content-Type": "application/json",
        },
        body: jsonEncode({}),
      );



      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // RETURN ONLY THE LIST INSIDE "InstallationChecklist"
        return data["InstallationChecklist"] as List<dynamic>;
      }

      return null;

    } catch (e) {
      print("Checklist error: $e");
      return null;
    }
  }


  static Future<bool> submitFinalChecklist({
    required int pumpId,
    required List<int> checklistIds,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
       final token = prefs.getString("accessToken");

      if (baseUrl == null || token == null) return false;

      final ids = checklistIds.join(",");

      final url = Uri.parse(
        "$baseUrl/FinaliseInstallation?PumpId=$pumpId&ChecklistIds=$ids",
      );

      final res = await http.get(
        url,
        headers: {"Authentication": token},
      );

      print("SUBMIT STATUS: ${res.statusCode}");
      print("SUBMIT BODY: ${res.body}");

      return res.statusCode == 200;
    } catch (e) {
      print("Submit error: $e");
      return false;
    }
  }


  // ================= UPDATE FIELD TEST STATUS =================
  static Future<bool> updateFieldTestStatus({
    required int pumpId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('accessToken') ?? "";

      final url = Uri.parse(
        "https://phmc.bitbison.in/appadapter_installer.asmx/UpdateFieldTestStatus?PumpId=$pumpId",
      );



      final res = await http.get(
        url,
        headers: {
          "Authentication": token, // ✅ MUST match Postman
          "Accept": "application/json",
        },
      );



      return res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }



}

// lib/services/api_service.dart
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final String baseUrl;
  ApiService({required this.baseUrl});

  Future<String?> getTokenFromPrefs() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString('accessToken');
  }

  Future<void> saveTokenToPrefs(String token) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('accessToken', token);
  }

  Future<String?> login({required String username, required String password}) async {
    final uri = Uri.parse('$baseUrl/login?UserName=$username&Password=$password&From=Mobile');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final body = json.decode(res.body);
      final token = body['Token'];
      if (token != null && token is String && token.isNotEmpty) {
        await saveTokenToPrefs(token);
        return token;
      }
    }
    return null;
  }

  Future<Map<String, String>> _authHeaders() async {
    final token = await getTokenFromPrefs();
    final headers = <String, String>{
      'Accept': '*/*',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authentication'] = token;
    }
    return headers;
  }

  Future<List<Map<String, dynamic>>> _getList(String path, {Map<String, String>? params}) async {
    String query = '';
    if (params != null && params.isNotEmpty) {
      query = '?' + params.entries.map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}').join('&');
    }
    final uri = Uri.parse('$baseUrl/$path$query');
    final headers = await _authHeaders();
    final res = await http.get(uri, headers: headers);
    if (res.statusCode == 200) {
      final body = json.decode(res.body) as Map<String, dynamic>;
      final arrayEntry = body.entries.firstWhere((e) => e.value is List, orElse: () => MapEntry('data', []));
      return List<Map<String, dynamic>>.from(arrayEntry.value);
    } else if (res.statusCode == 401) {
      throw Exception('Unauthorized (401)');
    } else {
      throw Exception('Failed ${res.statusCode}');
    }
  }

  Future<List<Map<String, dynamic>>> getStates({String search = ''}) async {
    return await _getList('getStates', params: {'SearchText': search});
  }

  Future<List<Map<String, dynamic>>> getDistricts({required int stateId, String search = ''}) async {
    return await _getList('getDistricts', params: {'StateId': stateId.toString(), 'SearchText': search});
  }

  Future<List<Map<String, dynamic>>> getBlocks({required int stateId, required int districtId, String search = ''}) async {
    return await _getList('getBlocks', params: {'StateId': stateId.toString(), 'DistrictId': districtId.toString(), 'SearchText': search});
  }

  Future<List<Map<String, dynamic>>> getVillages({required int stateId, required int districtId, required int blockId, String search = ''}) async {
    return await _getList('getVillages', params: {
      'StateId': stateId.toString(),
      'DistrictId': districtId.toString(),
      'BlockId': blockId.toString(),
      'SearchText': search,
      'PageNumber': '1',
      'PageSize': '1000'
    });
  }

  Future<List<Map<String, dynamic>>> getFeeders({required int stateId, required int districtId, required int blockId, String search = ''}) async {
    return await _getList('GetFeeders', params: {
      'StateId': stateId.toString(),
      'DistrictId': districtId.toString(),
      'BlockId': blockId.toString(),
      'SearchText': search,
      'PageNumber': '1',
      'PageSize': '1000'
    });
  }

  Future<http.Response> createInstallation(Map<String, String> params) async {
    final query = params.entries.map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}').join('&');
    final uri = Uri.parse('$baseUrl/createInstallation?$query');
    final headers = await _authHeaders();
    return await http.get(uri, headers: headers);
  }

  Future<bool> updateDischarge({
    required int pumpId,
    required double discharge,
    required String wefDate,
  }) async {
    final url =
        '$baseUrl/UpdateDischarge'
        '?PumpId=$pumpId'
        '&Discharge=${discharge.toStringAsFixed(2)}'
        '&Wef=$wefDate';

    final headers = await _authHeaders();


    try {
      final res = await http.get(Uri.parse(url), headers: headers);


      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);

        if (decoded is Map &&
            decoded['Status'] != null &&
            decoded['Status'].toString().toLowerCase() == 'success') {
          return true;
        }
      }

      return false;
    } catch (e, st) {
      debugPrintStack(stackTrace: st);
      return false;
    }
  }


}
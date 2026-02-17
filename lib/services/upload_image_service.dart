import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart';

class UploadService {
  static Future<bool> uploadPumpPhoto({
    required File image,
    required int id,
    required String type,
    required String baseUrl,
  }) async {
    try {
      final uri = Uri.parse("$baseUrl/UploadPhotos.ashx");


      final request = http.MultipartRequest(
        "POST",
        Uri.parse("$baseUrl/UploadPhotos.ashx"),
      );

      request.fields['Id'] = id.toString();
      request.fields['Type'] = type;

      final file = await http.MultipartFile.fromPath(
        'File1',
        image.path,
        filename: basename(image.path),
      );

      request.files.add(file);

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);




      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        return jsonData["Status"] == "Success";
      }

      return false;

    } catch (e, st) {

      return false;
    }
  }

}

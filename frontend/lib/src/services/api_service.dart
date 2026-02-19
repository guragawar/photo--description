import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/copy_result.dart';
import 'dart:typed_data';

class ApiService {
  static const String baseUrl = 'http://localhost:8000'; // Make sure port 8000 is forwarded

  Future<CopyResult> generateCopy(dynamic imageFile, String mode) async {
    var uri = Uri.parse('$baseUrl/api/generate-copy');
    var request = http.MultipartRequest('POST', uri);
    
    request.fields['mode'] = mode;

    if (kIsWeb) {
      // Assuming imageFile is XFile (from camera/image_picker)
      // We need to read bytes for web
      var bytes = await imageFile.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: 'upload.jpg',
          contentType: MediaType('image', 'jpeg'),
        ),
      );
    } else {
      // Native (Linux/Android/iOS)
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );
    }

    var streamedResponse = await request.send().timeout(
      const Duration(seconds: 120),
      onTimeout: () => throw Exception('请求超时（120秒），请检查网络或后端服务'),
    );
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return CopyResult.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to generate copy: ${response.body}');
    }
  }

  Future<Uint8List> enhanceImage(dynamic imageFile, String prompt) async {
    var uri = Uri.parse('$baseUrl/api/enhance-image');
    var request = http.MultipartRequest('POST', uri);
    
    request.fields['prompt'] = prompt;

    if (kIsWeb) {
       var bytes = await imageFile.readAsBytes();
       request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: 'upload.jpg',
          contentType: MediaType('image', 'jpeg'),
        ),
      );
    } else {
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      throw Exception('Failed to enhance image: ${response.body}');
    }
  }
}

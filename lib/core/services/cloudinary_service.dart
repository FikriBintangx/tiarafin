import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String cloudName = 'dooact1ur'; // dari dashboard kamu
  static const String uploadPreset = 'tiara_fin'; // nama preset yang kamu buat

  static Uri _endpoint() =>
      Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

  /// Upload satu file, return URL publik (secure_url)
  static Future<String> uploadFile(File file, {String? folder}) async {
    final req = http.MultipartRequest('POST', _endpoint());
    req.fields['upload_preset'] = uploadPreset;
    if (folder != null && folder.isNotEmpty) {
      req.fields['folder'] = folder;
    }
    req.files.add(await http.MultipartFile.fromPath('file', file.path));

    final resp = await req.send();
    final body = await resp.stream.bytesToString();
    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      final data = jsonDecode(body) as Map<String, dynamic>;
      return data['secure_url'] as String; // URL CDN
    } else {
      throw Exception('Cloudinary upload gagal: ${resp.statusCode} $body');
    }
  }

  /// Upload banyak file (berurutan), return list URL
  static Future<List<String>> uploadFiles(List<File> files,
      {String? folder}) async {
    final List<String> urls = [];
    for (final f in files) {
      final url = await uploadFile(f, folder: folder);
      urls.add(url);
    }
    return urls;
  }
}

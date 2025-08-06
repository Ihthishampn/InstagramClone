import 'dart:typed_data';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CloudinaryStorageMethods {
  final String uplodPreset = 'PostsAndProfileImages';
  final String cloudName = 'dqub5kfap';
  final String baseUrl = 'https://api.cloudinary.com';

  Future<String> uplodImageToStorage(
    String childName,
    Uint8List file,
    bool isPost,
  ) async {
    try {
      final url = Uri.parse('$baseUrl/v1_1/$cloudName/image/upload');

      var request = http.MultipartRequest('post', url);

      // add fields

      request.fields['upload_preset'] = uplodPreset;
      request.fields['folder'] = childName;

      // add file

      request.files.add(
        http.MultipartFile.fromBytes('file', file, filename: 'image.jpg'),
      );

      var response = await request.send();

      // handle response

     if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final jsonData = json.decode(responseData);
        return jsonData['secure_url']; // This is the image URL
      } else {
        throw Exception('Upload failed: ${response.statusCode}');
      }
    } catch (e) {      throw Exception('Upload error: $e');}
  }
}

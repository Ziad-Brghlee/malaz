import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';
import '../../../core/network/api_Client.dart';

class AuthService
{
  //register
  static Future<Map<String, dynamic>> register({
  required Map<String, String> data,
  File? idImage,
  File? profileImage,
  }) async
  {
    final uri = Uri.parse('${ApiConfig.baseUrl}/register');
    final request = http.MultipartRequest('POST', uri);

    request.fields.addAll(data);

    if (idImage != null)
    {
      request.files.add(
        await http.MultipartFile.fromPath('id_image', idImage.path),
      );
    }

    if (profileImage != null)
    {
      request.files.add(
        await http.MultipartFile.fromPath('profile_image', profileImage.path),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    else {
      throw Exception('Failed to login: ${response.body}');
    }
  }

  //login
  static Future<Map<String, dynamic>> login
      ({
    required String mobile,
    required String password,
  }) async
  {
    final response = await ApiClient.post
      (
      '/login',
      {
        'mobile': mobile,
        'password': password,
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    else {
      throw Exception('Failed to login: ${response.body}');
    }
  }


  //logout
  static Future<void> logout(String token) async
  {
    final response = await ApiClient.post
      (
      '/logout',
      {},
      token: token,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to logout: ${response.body}');
    }
  }
}
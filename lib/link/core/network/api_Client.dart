import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiClient 
{
  static Map<String, String> headers({String? token})
  {
    return
    {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
  //GET request
  static Future<http.Response> get
  (
   String endpoint, {String? token,}
  )async
  {
    final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    return await http.get(url, headers: headers(token: token));
  }
  //POST request
  static Future<http.Response> post
  (
    String endpoint,
    Map<String, dynamic> body, {String? token,}
  )async
  {
    final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
   return await http.post(url, headers: headers(token: token), body: jsonEncode(body));
  }
  //PUT request
  static Future<http.Response> put
  (
    String endpoint,
    Map<String, dynamic> body, {String? token,}
  )async
  {
    final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
   return await http.put(url, headers: headers(token: token), body: jsonEncode(body));
  }
  //DELETE request
  static Future<http.Response> delete
  (
   String endpoint, {String? token,}
  )async
  {
    final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    return await http.delete(url, headers: headers(token: token));
  }
}
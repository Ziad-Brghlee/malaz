import 'dart:convert';
import '../../../core/network/api_Client.dart';
import '../../../core/storage/token_storage.dart';
import 'package:untitled3/models/apartment.dart';
class AppartmentService {
  static Future<List<Apartment>> getApartments() async {
    final token = await TokenStorage.get();

    final response = await ApiClient.get(
      '/apartments',
      token: token,
    );

    if (response.statusCode == 200) {
      // 1. تحويل نص الاستجابة إلى List
      List<dynamic> data = jsonDecode(response.body);

      // 2. استخدام factory Apartment.fromJson لتحويل كل عنصر في القائمة
      return data.map((json) => Apartment.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load apartments: ${response.body}');
    }
  }
}
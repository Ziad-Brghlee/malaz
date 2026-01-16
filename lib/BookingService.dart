// services/booking_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/booking.dart';

class BookingService {
  static const String baseUrl = "http://10.0.2.2:8000/api";

  static Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // 1. جلب قائمة الحجوزات للمالك
  static Future<List<Booking>> getOwnerBookings() async {
    String? token = await getToken();
    final response = await http.get(
      Uri.parse("$baseUrl/bookings"),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      var responseData = json.decode(response.body);
      List<dynamic> data = responseData['data'];
      return data.map((json) => Booking.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load bookings");
    }
  }

  // 2. تحديث حالة الحجز (قبول أو رفض)
  static Future<bool> updateBookingStatus(int bookingId, String status) async {
    String? token = await getToken();
    final response = await http.put(
      Uri.parse("$baseUrl/bookings/$bookingId"),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'status': status}),
    );

    return response.statusCode == 200;
  }
}
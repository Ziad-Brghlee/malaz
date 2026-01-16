// models/booking.dart
import "package:untitled3/models/apartment.dart";

class Booking {
  final int id;
  final String startDate;
  final String endDate;
  final String status;
  final double totalPrice;
  final Apartment apartment;

  Booking({
    required this.id,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.totalPrice,
    required this.apartment,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    // دالة لتنظيف السعر من أي رموز غير رقمية مثل $
    double parsePrice(dynamic price) {
      if (price == null) return 0.0;
      if (price is num) return price.toDouble();
      if (price is String) {
        // إزالة $ وأي مسافات وتحويل النص إلى رقم
        String cleanPrice = price.replaceAll(RegExp(r'[^\d.]'), '');
        return double.tryParse(cleanPrice) ?? 0.0;
      }
      return 0.0;
    }

    return Booking(
      id: json['id'],
      startDate: json['start_date'],
      endDate: json['end_date'],
      status: json['status'],
      totalPrice: parsePrice(json['total_price']), // استخدام الدالة الجديدة هنا
      apartment: Apartment.fromJson(json['apartment']),
    );
  }
}
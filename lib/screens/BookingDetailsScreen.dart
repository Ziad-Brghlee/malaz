import 'package:flutter/material.dart';

class BookingDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> booking;
  final String lang; // اللغة

  const BookingDetailsScreen({
    super.key,
    required this.booking,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(lang == "ar" ? "تفاصيل الحجز" : "Booking Details"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${lang == "ar" ? "الاسم" : "Name"}: ${booking["name"]}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              "${lang == "ar" ? "التاريخ" : "Date"}: ${booking["date"]}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              "${lang == "ar" ? "المدة" : "Duration"}: ${booking["duration"]} ${booking["durationType"]}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              "${lang == "ar" ? "السعر لكل وحدة" : "Price per unit"}: \$${booking["price"]}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              "${lang == "ar" ? "السعر الكلي" : "Total Price"}: \$${booking["totalPrice"]}",
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
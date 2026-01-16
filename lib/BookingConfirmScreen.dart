import 'package:flutter/material.dart';

class BookingConfirmScreen extends StatelessWidget {
  final String homeTitle;
  final double price;
  final String durationType;
  final String startDate;
  final String endDate;

  const BookingConfirmScreen({
    super.key,
    required this.homeTitle,
    required this.price,
    required this.durationType,
    required this.startDate,
    required this.endDate,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Booking confirm"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Booking request has been sent successfully",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            Text("Appartment: $homeTitle", style: const TextStyle(fontSize: 18)),
            Text("total price: $price \$", style: const TextStyle(fontSize: 18)),
            Text("duration type: $durationType", style: const TextStyle(fontSize: 18)),
            Text("start date: $startDate", style: const TextStyle(fontSize: 18)),
            Text("end date: $endDate", style: const TextStyle(fontSize: 18)),

            const SizedBox(height: 30),

            const Text(
              "سيتم التواصل معك قريباً من قبل صاحب العقار لتأكيد التفاصيل.",
              style: TextStyle(fontSize: 16),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: const Text(
                  "العودة للرئيسية",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
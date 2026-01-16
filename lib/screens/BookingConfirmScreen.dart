import 'package:flutter/material.dart';

class BookingConfirmScreen extends StatelessWidget {
  final String homeTitle;
  final double price;
  final String durationType;
  final String startDate;
  final String endDate;
  final String lang; // اللغة

  const BookingConfirmScreen({
    super.key,
    required this.homeTitle,
    required this.price,
    required this.durationType,
    required this.startDate,
    required this.endDate,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(lang == "ar" ? "تأكيد الحجز" : "Booking Confirmation"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang == "ar"
                  ? "تم إرسال طلب الحجز بنجاح!"
                  : "Booking request sent successfully!",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text(
              "${lang == "ar" ? "العقار" : "Property"}: $homeTitle",
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              "${lang == "ar" ? "السعر الكلي" : "Total Price"}: $price \$",
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              "${lang == "ar" ? "نوع المدة" : "Duration Type"}: $durationType",
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              "${lang == "ar" ? "تاريخ البدء" : "Start Date"}: $startDate",
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              "${lang == "ar" ? "تاريخ الانتهاء" : "End Date"}: $endDate",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 30),
            Text(
              lang == "ar"
                  ? "سيتم التواصل معك قريباً من قبل صاحب العقار لتأكيد التفاصيل."
                  : "You will be contacted soon by the property owner to confirm details.",
              style: const TextStyle(fontSize: 16),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: Text(
                  lang == "ar" ? "العودة للرئيسية" : "Back to Home",
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

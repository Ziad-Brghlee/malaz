import 'package:flutter/material.dart';
import '../models/HomeModel.dart';
import 'BookingScreen.dart';

class ApartmentDetailsScreen extends StatelessWidget {
  final HomeModel home;
  final String lang;

  const ApartmentDetailsScreen({
    super.key,
    required this.home,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final bool isArabic = lang == "ar";

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? "تفاصيل الشقة" : "Apartment Details"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // عنوان الشقة
            Text(
              home.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            // الموقع
            Text(
              "${home.gov} - ${home.city}",
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 8),

            // السعر
            Text(
              "💰 ${home.price} \$ / ${home.durationType}",
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            // عنوان المواصفات
            Text(
              isArabic ? "المواصفات:" : "Features:",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            // الميزات
            if (home.hasWifi) Text(isArabic ? "✔ إنترنت" : "✔ WiFi"),
            if (home.hasParking) Text(isArabic ? "✔ موقف سيارات" : "✔ Parking"),
            if (home.hasAC) Text(isArabic ? "✔ مكيف" : "✔ AC"),

            const SizedBox(height: 20),

            // الصورة
            if (home.imageUrls.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  home.imageUrls[0],
                  height: 230,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              )
            else
              const Icon(Icons.image_not_supported, size: 100),

            const SizedBox(height: 30),

            // زر الحجز
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.book),
                label: Text(
                  isArabic ? "احجز الآن" : "Book Now",
                  style: const TextStyle(fontSize: 18),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookingScreen(
                        price: home.price,
                        durationType: home.durationType,
                        apartmentId: home.id, // ← الصحيح
                        apartmentName: home.title,
                        lang: lang,
                        ownerName: "غير محدد",
                        ownerPhone: "غير محدد",
                        ownerId: "غير محدد",
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/HomeModel.dart';
import 'BookingScreen.dart';
import 'FilterScreen.dart';
import 'MyBookingsScreen.dart';
import 'FavoritesScreen.dart';
import 'ApartmentDetailsScreen.dart';
import 'WalletScreen.dart';

class AllHomesScreen extends StatelessWidget {
  final String lang;
  final void Function(String)? onChangeLang;
  final void Function()? toggleTheme;
  final bool isDark;

  const AllHomesScreen({
    super.key,
    this.lang = "en",
    this.onChangeLang,
    this.toggleTheme,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isArabic = lang == "ar";

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? "كل الشقق" : "All Apartments"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            tooltip: isArabic ? "تصفية" : "Filter",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FilterScreen(
                    onChangeLang: onChangeLang ?? (newLang) {},
                    lang: lang,
                    toggleTheme: toggleTheme ?? () {},
                    isDark: isDark,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
            tooltip: isArabic ? "تغيير الثيم" : "Toggle Theme",
            onPressed: toggleTheme,
          ),
        ],
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.blue),
              child: Text(
                isArabic ? "القائمة" : "Menu",
                style: const TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.book),
              title: Text(isArabic ? "حجوزاتي" : "My Bookings"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MyBookingsScreen(lang: lang),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.favorite),
              title: Text(isArabic ? "المفضلة" : "Favorites"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FavoritesScreen(lang: lang),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: Text(isArabic ? "المحفظة" : "Wallet"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WalletScreen(lang: lang),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.language),
              title: Text(isArabic ? "تغيير اللغة" : "Change Language"),
              onTap: () {
                if (onChangeLang != null) {
                  onChangeLang!(isArabic ? "en" : "ar");
                }
              },
            ),
          ],
        ),
      ),

      body: ListView.builder(
        itemCount: allHomes.length,
        itemBuilder: (context, index) {
          final home = allHomes[index];

          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ApartmentDetailsScreen(home: home, lang: lang),
                ),
              );
            },
            child: Card(
              margin: const EdgeInsets.all(10),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🔥 صورة من URL
                    home.imageUrls.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              home.imageUrls[0],
                              width: double.infinity,
                              height: 180,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const SizedBox(
                                  height: 180,
                                  child: Center(
                                    child: Icon(Icons.broken_image, size: 60),
                                  ),
                                );
                              },
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return const SizedBox(
                                      height: 180,
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  },
                            ),
                          )
                        : const Icon(Icons.image_not_supported, size: 60),

                    const SizedBox(height: 8),

                    // العنوان
                    Text(
                      "${isArabic ? 'شقة في' : 'Apartment in'} ${home.city} ${home.hasAC ? (isArabic ? 'مع مكيف' : 'with AC') : ''}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      "${isArabic ? 'المحافظة' : 'Governorate'}: ${home.gov} - ${isArabic ? 'المدينة' : 'City'}: ${home.city}",
                    ),
                    Text(
                      "${isArabic ? 'السعر' : 'Price'}: \$${home.price} / ${isArabic ? 'أيام' : home.durationType}",
                    ),

                    const SizedBox(height: 6),

                    Wrap(
                      spacing: 8,
                      children: [
                        if (home.hasWifi)
                          Text("✔ ${isArabic ? 'انترنت WiFi' : 'WiFi'}"),
                        if (home.hasParking)
                          Text("✔ ${isArabic ? 'موقف سيارات' : 'Parking'}"),
                        if (home.hasAC)
                          Text("✔ ${isArabic ? 'مكيف هواء' : 'AC'}"),
                      ],
                    ),

                    const SizedBox(height: 12),

                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookingScreen(
                              price: home.price,
                              durationType: home.durationType,
                              apartmentId: home.id,
                              apartmentName: home.title,
                              lang: lang,
                              ownerName: "غير محدد",
                              ownerPhone: "غير محدد",
                              ownerId: "غير محدد",
                            ),
                          ),
                        );
                      },
                      child: Text(isArabic ? "اذهب للحجز" : "Book Now"),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 40),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'FilterResultsScreen.dart';
import 'MyBookingsScreen.dart';
import 'FavoritesScreen.dart';
import 'WalletScreen.dart';

class FilterScreen extends StatefulWidget {
  final void Function(String) onChangeLang;
  final void Function() toggleTheme;
  final bool isDark;
  final String lang;

  const FilterScreen({
    super.key,
    required this.onChangeLang,
    required this.toggleTheme,
    required this.isDark,
    required this.lang,
  });

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  String? selectedCity;
  String? selectedGov;
  double price = 0;
  String durationType = "Days";

  bool hasWifi = false;
  bool hasParking = false;
  bool hasAC = false;

  final Map<String, List<String>> govCityMap = {
    "Damascus": ["Al-Maliki", "Mazzeh", "Baramkeh"],
    "Aleppo": ["Al-Jamiliya", "Azaz", "Manbij"],
    "Homs": ["Rastan", "Al-Qusayr", "Al-Hawash"],
    "Hama": ["Mharda", "Masyaf", "Salamiyah"],
    "Latakia": ["Slanfa", "Jableh", "Ras Al-Basit"],
    "Tartous": ["Drakesh", "Baniyas", "Safita"],
  };

  final Map<String, String> govTranslations = {
    "Damascus": "دمشق",
    "Aleppo": "حلب",
    "Homs": "حمص",
    "Hama": "حماة",
    "Latakia": "اللاذقية",
    "Tartous": "طرطوس",
  };

  final Map<String, String> cityTranslations = {
    "Al-Maliki": "المالكي",
    "Mazzeh": "المزة",
    "Baramkeh": "البرامكة",
    "Al-Jamiliya": "الجميلية",
    "Azaz": "اعزاز",
    "Manbij": "منبج",
    "Rastan": "الرستن",
    "Al-Qusayr": "القصير",
    "Al-Hawash": "الحواش",
    "Mharda": "محردة",
    "Masyaf": "مصياف",
    "Salamiyah": "السلمية",
    "Slanfa": "صلنفة",
    "Jableh": "جبلة",
    "Ras Al-Basit": "رأس البسيط",
    "Drakesh": "دريكيش",
    "Baniyas": "بانياس",
    "Safita": "صافيتا",
  };

  List<String> getCitiesForGov(String? gov) {
    return govCityMap[gov] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lang == "ar" ? "فلترة" : "Filter"),
        centerTitle: true,
      ),

      // ⭐ Drawer كامل ومعدّل
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.blue),
              child: Text(
                widget.lang == "ar" ? "القائمة" : "Menu",
                style: const TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.book),
              title: Text(widget.lang == "ar" ? "حجوزاتي" : "My Bookings"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MyBookingsScreen(lang: widget.lang),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.favorite),
              title: Text(widget.lang == "ar" ? "المفضلة" : "Favorites"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FavoritesScreen(lang: widget.lang),
                  ),
                );
              },
            ),

            // ⭐ زر المحفظة الجديد
            ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: Text(widget.lang == "ar" ? "المحفظة" : "Wallet"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WalletScreen(lang: widget.lang),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.language),
              title: Text(
                widget.lang == "ar" ? "تغيير اللغة" : "Change Language",
              ),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(
                      widget.lang == "ar" ? "اختر اللغة" : "Select Language",
                    ),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: const Text("العربية"),
                          onTap: () {
                            widget.onChangeLang("ar");
                            Navigator.pop(context);
                          },
                        ),
                        ListTile(
                          title: const Text("English"),
                          onTap: () {
                            widget.onChangeLang("en");
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            ListTile(
              leading: Icon(widget.isDark ? Icons.dark_mode : Icons.light_mode),
              title: Text(
                widget.lang == "ar"
                    ? "الوضع الليلي / النهاري"
                    : "Dark / Light Mode",
              ),
              onTap: () {
                widget.toggleTheme();
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),

      // ⭐ باقي الصفحة كما هي
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text(
              widget.lang == "ar" ? "المحافظة" : "Province",
              style: const TextStyle(fontSize: 16),
            ),
            DropdownButtonFormField(
              initialValue: selectedGov,
              items: govCityMap.keys.map((gov) {
                return DropdownMenuItem(
                  value: gov,
                  child: Text(
                    widget.lang == "ar" ? govTranslations[gov] ?? gov : gov,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedGov = value;
                  selectedCity = null;
                });
              },
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),

            const SizedBox(height: 20),

            Text(
              widget.lang == "ar" ? "المدينة" : "City",
              style: const TextStyle(fontSize: 16),
            ),
            DropdownButtonFormField(
              initialValue: selectedCity,
              items: getCitiesForGov(selectedGov).map((city) {
                return DropdownMenuItem(
                  value: city,
                  child: Text(
                    widget.lang == "ar" ? cityTranslations[city] ?? city : city,
                  ),
                );
              }).toList(),
              onChanged: (value) => setState(() => selectedCity = value),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),

            const SizedBox(height: 20),

            Text(
              widget.lang == "ar" ? "نوع المدة" : "Duration Type",
              style: const TextStyle(fontSize: 16),
            ),
            DropdownButtonFormField<String>(
              initialValue: durationType,
              items: [
                DropdownMenuItem(
                  value: "Days",
                  child: Text(widget.lang == "ar" ? "أيام" : "Days"),
                ),
                DropdownMenuItem(
                  value: "Months",
                  child: Text(widget.lang == "ar" ? "أشهر" : "Months"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  durationType = value!;
                });
              },
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),

            const SizedBox(height: 20),

            Text(
              widget.lang == "ar"
                  ? "السعر بالدولار (${durationType == "Days" ? "أيام" : "أشهر"})"
                  : "Price in USD ($durationType)",
              style: const TextStyle(fontSize: 16),
            ),
            TextFormField(
              initialValue: price.toStringAsFixed(0),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: widget.lang == "ar"
                    ? "أدخل السعر بالدولار"
                    : "Enter price in USD",
              ),
              onChanged: (value) {
                final parsed = double.tryParse(value);
                if (parsed != null) {
                  setState(() => price = parsed);
                }
              },
            ),

            const SizedBox(height: 20),

            Text(
              widget.lang == "ar" ? "المميزات" : "Features",
              style: const TextStyle(fontSize: 16),
            ),
            CheckboxListTile(
              title: Text(
                widget.lang == "ar" ? "انترنت WiFi" : "WiFi Internet",
              ),
              value: hasWifi,
              onChanged: (value) => setState(() => hasWifi = value!),
            ),
            CheckboxListTile(
              title: Text(widget.lang == "ar" ? "موقف سيارات" : "Parking"),
              value: hasParking,
              onChanged: (value) => setState(() => hasParking = value!),
            ),
            CheckboxListTile(
              title: Text(
                widget.lang == "ar" ? "مكيف هواء" : "Air Conditioner",
              ),
              value: hasAC,
              onChanged: (value) => setState(() => hasAC = value!),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FilterResultsScreen(
                        selectedGov: selectedGov,
                        selectedCity: selectedCity,
                        price: price,
                        durationType: durationType,
                        hasWifi: hasWifi,
                        hasParking: hasParking,
                        hasAC: hasAC,
                        lang: widget.lang,
                      ),
                    ),
                  );
                },
                child: Text(
                  widget.lang == "ar" ? "بحث" : "Search",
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

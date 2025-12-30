import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'BookingScreen.dart';
import 'HomeModel.dart';

class FilterResultsScreen extends StatefulWidget {
  final String? selectedGov;
  final String? selectedCity;
  final double price;
  final String durationType;
  final bool hasWifi;
  final bool hasParking;
  final bool hasAC;
  final String lang;

  const FilterResultsScreen({
    super.key,
    this.selectedGov,
    this.selectedCity,
    required this.price,
    required this.durationType,
    required this.hasWifi,
    required this.hasParking,
    required this.hasAC,
    required this.lang,
  });

  @override
  State<FilterResultsScreen> createState() => _FilterResultsScreenState();
}

class _FilterResultsScreenState extends State<FilterResultsScreen> {
  List<String> favorites = [];

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    favorites = prefs.getStringList("favorites") ?? [];
    setState(() {});
  }

  Future<void> toggleFavorite(String id) async {
    final prefs = await SharedPreferences.getInstance();

    if (favorites.contains(id)) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }

    await prefs.setStringList("favorites", favorites);
    setState(() {});
  }

  Map<String, String> getGovTranslations() => {
        "Damascus": "دمشق",
        "Aleppo": "حلب",
        "Homs": "حمص",
        "Hama": "حماة",
        "Latakia": "اللاذقية",
        "Tartous": "طرطوس",
      };

  Map<String, String> getCityTranslations() => {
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

  String getDurationLabel(String type) {
    return widget.lang == "ar"
        ? (type == "Days" ? "أيام" : "أشهر")
        : (type == "Days" ? "Days" : "Months");
  }

  String getTranslatedTitle(HomeModel home) {
    final city = widget.lang == "ar"
        ? getCityTranslations()[home.city] ?? home.city
        : home.city;
    return widget.lang == "ar"
        ? "شقة في $city${home.hasAC ? " مع مكيف" : ""}"
        : "Apartment in $city${home.hasAC ? " with AC" : ""}";
  }

  @override
  Widget build(BuildContext context) {
    final filteredHomes = allHomes.where((home) {
      if (widget.selectedGov != null &&
          widget.selectedGov!.isNotEmpty &&
          home.gov != widget.selectedGov) {
        return false;
      }
      if (widget.selectedCity != null &&
          widget.selectedCity!.isNotEmpty &&
          home.city != widget.selectedCity) {
        return false;
      }
      if (widget.price > 0 && home.price != widget.price) return false;
      if (widget.durationType.isNotEmpty &&
          home.durationType != widget.durationType) {
        return false;
      }
      if (widget.hasWifi && !home.hasWifi) return false;
      if (widget.hasParking && !home.hasParking) return false;
      if (widget.hasAC && !home.hasAC) return false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lang == "ar" ? "النتائج" : "Results"),
        centerTitle: true,
      ),
      body: filteredHomes.isEmpty
          ? Center(
              child: Text(
                widget.lang == "ar"
                    ? "لا توجد شقق في هذه المنطقة"
                    : "No apartments found in this area",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            )
          : ListView.builder(
              itemCount: filteredHomes.length,
              itemBuilder: (context, index) {
                final home = filteredHomes[index];
                final gov = widget.lang == "ar"
                    ? getGovTranslations()[home.gov] ?? home.gov
                    : home.gov;
                final city = widget.lang == "ar"
                    ? getCityTranslations()[home.city] ?? home.city
                    : home.city;

                final isFav = favorites.contains(home.id);

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          SizedBox(
                            height: 200,
                            child: PageView(
                              children: home.imageUrls.map((url) {
                                return Image.asset(
                                  url,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                );
                              }).toList(),
                            ),
                          ),
                          Positioned(
                            right: 10,
                            top: 10,
                            child: IconButton(
                              icon: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                color: Colors.red,
                                size: 30,
                              ),
                              onPressed: () => toggleFavorite(home.id),
                            ),
                          ),
                        ],
                      ),

                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              getTranslatedTitle(home),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "${widget.lang == "ar" ? "المحافظة" : "Gov"}: $gov - "
                              "${widget.lang == "ar" ? "المدينة" : "City"}: $city",
                            ),
                            Text(
                              "${widget.lang == "ar" ? "السعر" : "Price"}: ${home.price} \$ / ${getDurationLabel(home.durationType)}",
                            ),
                            if (home.hasWifi)
                              Text("✔ ${widget.lang == "ar" ? "انترنت WiFi" : "WiFi Internet"}"),
                            if (home.hasParking)
                              Text("✔ ${widget.lang == "ar" ? "موقف سيارات" : "Parking"}"),
                            if (home.hasAC)
                              Text("✔ ${widget.lang == "ar" ? "مكيف هواء" : "Air Conditioner"}"),

                            const SizedBox(height: 10),

                            ElevatedButton(
                              onPressed: () async {
                                final newBooking = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BookingScreen(
                                      price: home.price,
                                      durationType: home.durationType,
                                      apartmentId: home.id,
                                      apartmentName: home.title,
                                      lang: widget.lang,
                                      ownerName: home.ownerName,
                                      ownerPhone: home.ownerPhone,
                                      ownerId: home.id,
                                    ),
                                  ),
                                );

                                if (newBooking != null) {
                                  Navigator.pushNamed(
                                    context,
                                    "/MyBookingsScreen",
                                    arguments: newBooking,
                                  );
                                }
                              },
                              child: Text(widget.lang == "ar" ? "اذهب للحجز" : "Go to Booking"),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
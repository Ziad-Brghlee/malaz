import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'HomeModel.dart';
import 'BookingScreen.dart';

class FavoritesScreen extends StatefulWidget {
  final String lang;

  const FavoritesScreen({super.key, required this.lang});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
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

  @override
  Widget build(BuildContext context) {
    final favHomes = allHomes.where((home) => favorites.contains(home.id)).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lang == "ar" ? "المفضلة" : "Favorites"),
        centerTitle: true,
      ),
      body: favHomes.isEmpty
          ? Center(
              child: Text(
                widget.lang == "ar"
                    ? "لا توجد شقق في المفضلة"
                    : "No favorite apartments yet",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            )
          : ListView.builder(
              itemCount: favHomes.length,
              itemBuilder: (context, index) {
                final home = favHomes[index];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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

                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              home.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Text("${widget.lang == "ar" ? "المحافظة" : "Gov"}: ${home.gov}"),
                            Text("${widget.lang == "ar" ? "المدينة" : "City"}: ${home.city}"),
                            Text("${widget.lang == "ar" ? "السعر" : "Price"}: ${home.price} \$"),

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
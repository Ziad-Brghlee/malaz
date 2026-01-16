import 'package:flutter/material.dart';
import 'EditBookingScreen.dart';

class CurrentBookingsScreen extends StatefulWidget {
  final String lang; // اللغة

  const CurrentBookingsScreen({super.key, required this.lang});

  @override
  State<CurrentBookingsScreen> createState() => _CurrentBookingsScreenState();
}

class _CurrentBookingsScreenState extends State<CurrentBookingsScreen> {
  List<Map<String, dynamic>> currentBookings = [
    {
      "name": "Ziad",
      "date": "2025-02-01",
      "duration": 3,
      "durationType": "Days",
      "price": 50.0,
      "totalPrice": 150.0,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lang == "ar" ? "الحجوزات الحالية" : "Current Bookings"),
        centerTitle: true,
      ),
      body: currentBookings.isEmpty
          ? Center(
              child: Text(
                widget.lang == "ar"
                    ? "لا توجد حجوزات حالية"
                    : "No current bookings",
              ),
            )
          : ListView.builder(
              itemCount: currentBookings.length,
              itemBuilder: (context, index) {
                final booking = currentBookings[index];

                return Card(
                  margin: const EdgeInsets.all(12),
                  child: ListTile(
                    title: Text(
                      "${widget.lang == "ar" ? "الاسم" : "Name"}: ${booking["name"]}",
                    ),
                    subtitle: Text(
                      "${widget.lang == "ar" ? "التاريخ" : "Date"}: ${booking["date"]}",
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditBookingScreen(
                              oldName: booking["name"],
                              oldDate: booking["date"],
                              oldDurationValue: booking["duration"],
                              price: booking["price"],
                              durationType: booking["durationType"],
                              lang: widget.lang, // ✅ تمرير اللغة
                            ),
                          ),
                        );

                        if (result != null) {
                          setState(() {
                            currentBookings[index] = {
                              "name": result.name,
                              "date": result.date,
                              "duration": result.duration,
                              "durationType": booking["durationType"],
                              "price": booking["price"],
                              "totalPrice": result.totalPrice,
                            };
                          });
                        }
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
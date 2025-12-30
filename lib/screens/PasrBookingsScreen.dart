import 'package:flutter/material.dart';

class PastBookingsScreen extends StatelessWidget {
  final String lang; // اللغة

  const PastBookingsScreen({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> allBookings = [
      {
        "name": "Ziad",
        "date": "2024-12-01",
        "guests": 2,
        "duration": 3,
        "pricePerUnit": 200.0,
        "durationType": "Days",
      },
      {
        "name": "Ahmad",
        "date": "2023-05-10",
        "guests": 1,
        "duration": 1,
        "pricePerUnit": 150.0,
        "durationType": "Months",
      },
    ];

    final today = DateTime.now();
    List<Map<String, dynamic>> pastBookings = allBookings.where((booking) {
      final bookingDate = DateTime.parse(booking["date"]);
      return bookingDate.isBefore(today);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(lang == "ar" ? "الحجوزات السابقة" : "Past Bookings"),
        centerTitle: true,
      ),
      body: pastBookings.isEmpty
          ? Center(
              child: Text(
                lang == "ar" ? "لا توجد حجوزات سابقة" : "No past bookings",
                style: const TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: pastBookings.length,
              itemBuilder: (context, index) {
                final booking = pastBookings[index];
                final totalPrice =
                    booking["pricePerUnit"] * booking["duration"];

                return Card(
                  margin: const EdgeInsets.all(12),
                  child: ListTile(
                    title: Text(
                      "${lang == "ar" ? "الاسم" : "Name"}: ${booking["name"]}",
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "${lang == "ar" ? "التاريخ" : "Date"}: ${booking["date"]}",
                        ),
                        Text(
                          "${lang == "ar" ? "عدد الضيوف" : "Guests"}: ${booking["guests"]}",
                        ),
                        Text(
                          "${lang == "ar" ? "المدة" : "Duration"}: ${booking["duration"]} ${booking["durationType"]}",
                        ),
                        Text(
                          "${lang == "ar" ? "السعر الكلي" : "Total Price"}: $totalPrice \$",
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

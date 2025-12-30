import 'package:flutter/material.dart';

class CanceledBookingsScreen extends StatelessWidget {
  final String lang; // اللغة

  const CanceledBookingsScreen({super.key, required this.lang});

  @override
  Widget build(BuildContext context) { 
    List<Map<String, dynamic>> canceledBookings = [
      {
        "name": "Ziad",
        "date": "2024-11-10",
        "guests": 2,
        "duration": 3,
        "pricePerUnit": 200.0,
        "durationType": "Days",
        "status": "Canceled",
      },
      {
        "name": "Ahmad",
        "date": "2023-08-05",
        "guests": 1,
        "duration": 1,
        "pricePerUnit": 150.0,
        "durationType": "Months",
        "status": "Canceled",
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(lang == "ar" ? "الحجوزات الملغاة" : "Canceled Bookings"),
        centerTitle: true,
      ), 
      body: canceledBookings.isEmpty
          ? Center(
              child: Text(
                lang == "ar"
                    ? "لا توجد حجوزات ملغاة"
                    : "No canceled bookings",
                style: const TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: canceledBookings.length,
              itemBuilder: (context, index) {
                final booking = canceledBookings[index];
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
                        const SizedBox(height: 6),
                        Text(
                          "${lang == "ar" ? "الحالة" : "Status"}: ${lang == "ar" ? "ملغاة" : "Canceled"}",
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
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
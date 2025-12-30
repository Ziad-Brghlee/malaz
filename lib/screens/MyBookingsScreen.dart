import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'EditBookingScreen.dart';
import 'NotificationsScreen.dart';
import 'BookingData.dart';
import 'ChatScreen.dart';

class MyBookingsScreen extends StatefulWidget {
  final String lang;

  const MyBookingsScreen({super.key, required this.lang});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  List<Map<String, dynamic>> allBookings = [];
  Map<String, dynamic>? pendingBooking;

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  Future<void> loadBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString("bookings");
    if (data != null) {
      setState(() {
        allBookings = List<Map<String, dynamic>>.from(jsonDecode(data));
      });
    }
  }

  Future<void> saveBookings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("bookings", jsonEncode(allBookings));
  }

  DateTime fixDate(String date) {
    final d = DateTime.tryParse(date);
    if (d != null) return d;

    if (date.contains("/")) {
      final p = date.split("/");
      return DateTime(int.parse(p[2]), int.parse(p[1]), int.parse(p[0]));
    }

    if (date.contains("-")) {
      final p = date.split("-");
      return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
    }

    throw Exception("Invalid date format: $date");
  }

  bool isDateAvailable(
    String from,
    String to,
    String apartmentId, {
    String? ignoreId,
  }) {
    final newStart = fixDate(from);
    final newEnd = fixDate(to);

    for (final booking in allBookings) {
      if (ignoreId != null && booking["id"] == ignoreId) continue;

      if (booking["apartmentId"] == apartmentId) {
        final existingStart = fixDate(booking["start date"]);
        final existingEnd = fixDate(booking["End date"]);

        final overlap =
            newStart.isBefore(existingEnd) && newEnd.isAfter(existingStart);

        if (overlap) return false;
      }
    }
    return true;
  }

  Future<void> handleNewBooking(Map<String, dynamic> newBooking) async {
    final apartmentId = newBooking["apartmentId"];
    final from = newBooking["start date"];
    final to = newBooking["End date"];

    if (apartmentId == null || from == null || to == null) {
      pendingBooking = null;
      return;
    }

    newBooking["id"] ??= DateTime.now().millisecondsSinceEpoch.toString();

    if (!isDateAvailable(from, to, apartmentId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.lang == "ar"
                ? "هذه الشقة محجوزة في هذا النطاق الزمني"
                : "This apartment is already booked in this time range",
          ),
          backgroundColor: Colors.red,
        ),
      );
      pendingBooking = null;
      return;
    }

    newBooking["status"] = "pending";
    allBookings.add(newBooking);
    await saveBookings();
    setState(() {});
    pendingBooking = null;
  }

  @override
  Widget build(BuildContext context) {
    final newBooking =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (newBooking != null &&
        newBooking["isNewBooking"] == true &&
        pendingBooking == null) {
      pendingBooking = newBooking;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        handleNewBooking(newBooking);
      });
    }

    final currentBookings = allBookings
        .where((b) => b["status"] == "approved")
        .toList();
    final pastBookings = allBookings
        .where((b) => b["status"] == "completed")
        .toList();
    final cancelledBookings = allBookings
        .where((b) => b["status"] == "cancelled")
        .toList();
    final pendingBookings = allBookings
        .where((b) => b["status"] == "pending")
        .toList();

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.lang == "ar" ? "حجوزاتي" : "My Bookings"),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        NotificationsScreen(lang: widget.lang),
                  ),
                );
              },
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: widget.lang == "ar" ? "الحالية" : "Current"),
              Tab(text: widget.lang == "ar" ? "السابقة" : "Past"),
              Tab(text: widget.lang == "ar" ? "الملغاة" : "Cancelled"),
              Tab(text: widget.lang == "ar" ? "قيد الانتظار" : "Pending"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            buildBookingList(currentBookings),
            buildBookingList(pastBookings, showRating: true),
            buildBookingList(cancelledBookings),
            buildBookingList(pendingBookings, allowEditCancel: true),
          ],
        ),
      ),
    );
  }

  Widget buildBookingList(
    List<Map<String, dynamic>> bookings, {
    bool allowEditCancel = false,
    bool showRating = false,
  }) {
    if (bookings.isEmpty) {
      return Center(
        child: Text(
          widget.lang == "ar" ? "لا توجد حجوزات" : "No bookings",
          style: const TextStyle(fontSize: 18),
        ),
      );
    }

    return ListView.builder(
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        final totalPrice =
            (booking["pricePerUnit"] ?? 0) * (booking["duration"] ?? 0);

        return Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${widget.lang == "ar" ? "العقار" : "Apartment"}: ${booking["apartmentName"]}",
                ),
                Text(
                  "${widget.lang == "ar" ? "الاسم" : "Name"}: ${booking["name"]}",
                ),
                Text(
                  "${widget.lang == "ar" ? "تاريخ البدء" : "Start date"}: ${booking["start date"]}",
                ),
                Text(
                  "${widget.lang == "ar" ? "تاريخ الانتهاء" : "End date"}: ${booking["End date"]}",
                ),
                Text(
                  "${widget.lang == "ar" ? "المدة" : "Duration"}: ${booking["duration"]} ${booking["durationType"]}",
                ),
                Text(
                  "${widget.lang == "ar" ? "السعر الكلي" : "Total Price"}: $totalPrice \$",
                ),

                Text(
                  "${widget.lang == "ar" ? "الحالة" : "Status"}: ${booking["status"]}",
                  style: TextStyle(
                    color: booking["status"] == "pending"
                        ? Colors.orange
                        : booking["status"] == "cancelled"
                        ? Colors.red
                        : booking["status"] == "completed"
                        ? Colors.blue
                        : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    if (allowEditCancel)
                      ElevatedButton(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditBookingScreen(
                                oldName: booking["name"],
                                oldDate: booking["start date"],
                                oldDurationValue: booking["duration"],
                                price: booking["pricePerUnit"],
                                durationType: booking["durationType"],
                                lang: widget.lang,
                              ),
                            ),
                          );

                          if (result != null && result is BookingData) {
                            final newStart = result.date;

                            final newEnd = fixDate(result.date)
                                .add(Duration(days: result.duration))
                                .toString()
                                .split(" ")[0];

                            final apartmentId = booking["apartmentId"];
                            final bookingId = booking["id"];

                            if (!isDateAvailable(
                              newStart,
                              newEnd,
                              apartmentId,
                              ignoreId: bookingId,
                            )) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    widget.lang == "ar"
                                        ? "لا يمكن تعديل الحجز لأن التاريخ متداخل"
                                        : "Cannot edit booking due to date conflict",
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }

                            setState(() {
                              booking["name"] = result.name;
                              booking["start_date"] = newStart;
                              booking["End_date"] = newEnd;
                              booking["duration"] = result.duration;
                              booking["totalPrice"] = result.totalPrice;
                            });

                            await saveBookings();
                          }
                        },
                        child: Text(widget.lang == "ar" ? "تعديل" : "Edit"),
                      ),

                    const SizedBox(width: 10),

                    if (allowEditCancel)
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        onPressed: () async {
                          setState(() {
                            booking["status"] = "cancelled";
                          });
                          await saveBookings();
                        },
                        child: Text(widget.lang == "ar" ? "إلغاء" : "Cancel"),
                      ),

                    const SizedBox(width: 10),

                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatScreen(
                              lang: widget.lang,
                              ownerName: booking["ownerName"] ?? "Owner",
                              currentUserId: booking["name"],
                              ownerId:
                                  booking["ownerId"] ?? booking["apartmentId"],
                            ),
                          ),
                        );
                      },
                      child: Text(widget.lang == "ar" ? "محادثة" : "Chat"),
                    ),

                    if (showRating)
                      ElevatedButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(
                                widget.lang == "ar"
                                    ? "قيّم الشقة"
                                    : "Rate Apartment",
                              ),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Slider(
                                    value: booking["rating"]?.toDouble() ?? 0,
                                    min: 0,
                                    max: 5,
                                    divisions: 5,
                                    label: (booking["rating"] ?? 0).toString(),
                                    onChanged: (value) {
                                      setState(() {
                                        booking["rating"] = value;
                                      });
                                    },
                                  ),
                                  TextField(
                                    decoration: InputDecoration(
                                      labelText: widget.lang == "ar"
                                          ? "تعليقك"
                                          : "Your comment",
                                    ),
                                    onChanged: (value) {
                                      booking["comment"] = value;
                                    },
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () async {
                                    await saveBookings();
                                    Navigator.pop(context);
                                  },
                                  child: Text(
                                    widget.lang == "ar" ? "إرسال" : "Submit",
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Text(widget.lang == "ar" ? "تقييم" : "Rate"),
                      ),
                  ],
                ),

                if (booking["rating"] != null)
                  Text(
                    "${widget.lang == "ar" ? "التقييم" : "Rating"}: ${booking["rating"]}/5",
                  ),

                if (booking["comment"] != null &&
                    booking["comment"].toString().isNotEmpty)
                  Text(
                    "${widget.lang == "ar" ? "التعليق" : "Comment"}: ${booking["comment"]}",
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

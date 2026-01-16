import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:untitled3/BookingDetailsPage.dart';
import 'package:untitled3/main.dart';
import 'package:untitled3/models/booking.dart';

import 'BookingService.dart';

class OwnerBookingsPage extends StatefulWidget {
  @override
  _OwnerBookingsPageState createState() => _OwnerBookingsPageState();
}

class _OwnerBookingsPageState extends State<OwnerBookingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Booking> pendingBookings = [];
  List<Booking> confirmedBookings = [];
  bool isLoading = false;



  void _checkForNewBookings(List<Booking> bookings) {
    if (bookings.isNotEmpty) {
      _showLocalNotification();
    }
  }

  void _showLocalNotification() {
    notifications.show(
      0,
      'New booking!',
      'You have a new booking request',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'booking_channel',
          'Booking Requests',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadBookings();
  }

  // داخل كلاس _OwnerBookingsPageState في ملف OwnerBookingPage.dart

  Future<void> _loadBookings() async {
    setState(() => isLoading = true);

    try {
      // 1. جلب الحجوزات من السيرفر
      List<Booking> allBookings = await BookingService.getOwnerBookings();

      setState(() {
        // 2. توزيع الحجوزات حسب الحالة
        pendingBookings = allBookings.where((b) => b.status == 'pending' || b.status == 'pending_modification').toList();
        confirmedBookings = allBookings.where((b) => b.status == 'confirmed').toList();

        isLoading = false;
      });

      // 🔔 إشعار محلي إذا وُجدت طلبات جديدة (اختياري)
      if (pendingBookings.isNotEmpty) {
        _showLocalNotification();
      }

    } catch (e) {
      setState(() => isLoading = false);
      Get.snackbar("Error", "Failed to load bookings from server");
    }
  }

// تعديل دالة التحديث لتستخدم السيرفر فعلياً
  void _updateBookingStatus(int bookingId, String status) async {
    setState(() => isLoading = true);

    bool success = await BookingService.updateBookingStatus(bookingId, status);

    if (success) {
      Get.snackbar("Success", "Status updated to $status");
      await _loadBookings(); // إعادة تحميل القائمة بعد التحديث
    } else {
      setState(() => isLoading = false);
      Get.snackbar("Error", "Failed to update status");
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Booking Requests'.tr),
        backgroundColor: Colors.brown,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Pending'.tr),
            Tab(text: 'Confirmed'.tr),
          ],
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : TabBarView(
        controller: _tabController,
        children: [
          _buildPendingList(),
          _buildConfirmedList(),
        ],
      ),
    );
  }

  Widget _buildPendingList() {
    if (pendingBookings.isEmpty) {
      return Center(child: Text('No pending bookings'.tr));
    }

    return ListView.builder(
      itemCount: pendingBookings.length,
      itemBuilder: (context, index) {
        final booking = pendingBookings[index];
        return _bookingCard(booking, showActions: true);
      },
    );
  }

  Widget _buildConfirmedList() {
    if (confirmedBookings.isEmpty) {
      return Center(child: Text('No confirmed bookings'.tr));
    }

    return ListView.builder(
      itemCount: confirmedBookings.length,
      itemBuilder: (context, index) {
        final booking = confirmedBookings[index];
        return _bookingCard(booking);
      },
    );
  }

  Widget _bookingCard(Booking booking, {bool showActions = false}) {
    return InkWell(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BookingDetailsPage(booking: booking),
          ),
        );

        if (result == 'confirmed' || result == 'rejected') {
          _updateBookingStatus(booking.id, result);
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              booking.apartment.title,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text('${'From:'.tr} ${booking.startDate}'),
            Text('${'To:'.tr} ${booking.endDate}'),
            Text(
              '${'Total:'.tr} ${booking.totalPrice} \$',
              style: TextStyle(
                color: Colors.brown,
                fontWeight: FontWeight.bold,
              ),
            ),

            if (showActions) ...[
              SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () =>
                          _updateBookingStatus(booking.id, 'confirmed'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      child: Text('Accept'.tr),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () =>
                          _updateBookingStatus(booking.id, 'rejected'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: Text('Reject'.tr),
                    ),
                  ),
                ],
              ),
            ]
          ],
        ),
      ),
    );
  }
}

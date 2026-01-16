// pages/booking_details_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:untitled3/models/booking.dart';
import 'BookingService.dart'; // تأكدي من استيراد السيرفر

class BookingDetailsPage extends StatefulWidget {
  final Booking booking;
  const BookingDetailsPage({Key? key, required this.booking}) : super(key: key);

  @override
  State<BookingDetailsPage> createState() => _BookingDetailsPageState();
}

class _BookingDetailsPageState extends State<BookingDetailsPage> {
  bool isProcessing = false;

  // دالة التعامل مع تغيير الحالة (قبول أو رفض)
  Future<void> _handleStatusUpdate(String newStatus) async {
    setState(() => isProcessing = true);

    try {
      bool success = await BookingService.updateBookingStatus(widget.booking.id, newStatus);

      if (success) {
        Get.snackbar("نجاح", "تم تحديث حالة الحجز بنجاح",
            backgroundColor: Colors.green, colorText: Colors.white);
        Navigator.pop(context, true); // العودة مع قيمة true لتحديث القائمة السابقة
      } else {
        Get.snackbar("خطأ", "فشل في تحديث الحالة، تأكد من رصيد المحفظة أو الصلاحيات",
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      print("Error: $e");
      Get.snackbar("خطأ", "حدث خطأ غير متوقع");
    } finally {
      setState(() => isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final apartment = widget.booking.apartment;

    return Scaffold(
      appBar: AppBar(
        title: Text('Booking Details'.tr),
        backgroundColor: Colors.brown,
      ),
      body: isProcessing
          ? Center(child: CircularProgressIndicator(color: Colors.brown))
          : SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Apartment Info'.tr),
            _infoRow('Title'.tr, apartment.title),
            _infoRow('Location'.tr, '${apartment.city} - ${apartment.province}'),
            _infoRow('Price / night'.tr, '${apartment.price} \$'),

            SizedBox(height: 20),

            _sectionTitle('Booking Info'.tr),
            _infoRow('Start Date'.tr, widget.booking.startDate),
            _infoRow('End Date'.tr, widget.booking.endDate),
            _infoRow('Total Price'.tr, '${widget.booking.totalPrice} \$'),
            _statusChip(widget.booking.status),

            // أزرار التحكم تظهر فقط إذا كان الحجز معلقاً أو يحتاج تعديل
            if (widget.booking.status == 'pending' || widget.booking.status == 'pending_modification') ...[
              SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handleStatusUpdate('confirmed'),
                      icon: Icon(Icons.check),
                      label: Text('Accept'.tr),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handleStatusUpdate('rejected'),
                      icon: Icon(Icons.close),
                      label: Text('Reject'.tr),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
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

  // --- Widgets المساعدة (نفس التي كانت لديك) ---
  Widget _sectionTitle(String text) => Text(text, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold));

  Widget _infoRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(flex: 3, child: Text(label, style: TextStyle(color: Colors.grey[700]))),
        Expanded(flex: 5, child: Text(value, style: TextStyle(fontWeight: FontWeight.w500))),
      ],
    ),
  );

  Widget _statusChip(String status) {
    Color color;
    switch(status) {
      case 'confirmed': color = Colors.green; break;
      case 'rejected': color = Colors.red; break;
      case 'cancelled': color = Colors.grey; break;
      default: color = Colors.orange;
    }
    return Chip(label: Text(status.tr), backgroundColor: color.withOpacity(0.15), labelStyle: TextStyle(color: color));
  }
}
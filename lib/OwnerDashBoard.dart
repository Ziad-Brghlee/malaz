import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'ApartmentService.dart';
import 'ApartmentsListPage.dart';
import 'OwnerBookingPage.dart';
import 'OwnerReviewScreen.dart';
import 'WalletPage.dart';
import 'theme_controller.dart';
import 'login.dart';

class OwnerDashboardPage extends StatefulWidget {
  const OwnerDashboardPage({Key? key}) : super(key: key);

  @override
  State<OwnerDashboardPage> createState() => _OwnerDashboardPageState();
}

class _OwnerDashboardPageState extends State<OwnerDashboardPage> {
  // متغيرات لتخزين الإحصائيات القادمة من السيرفر
  double totalRevenue = 0.0;
  int newBookings = 0;
  int totalApartments = 0;
  double averageRating = 0.0;
  bool isLoading = true;

  final String baseUrl = "http://10.0.2.2:8000/api";

  @override
  void initState() {
    super.initState();
    fetchDashboardStats();
  }

  /// جلب الإحصائيات من السيرفر
  Future<void> fetchDashboardStats() async {
    print("--- محاولة جلب إحصائيات لوحة التحكم ---");
    setState(() => isLoading = true);

    try {
      String? token = await ApartmentService.getToken();
      final response = await http.get(
        Uri.parse("$baseUrl/owner/dashboard"),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        // ملاحظة هامة: إذا كان الرد لا يحتوي على مفتاح 'data' مباشرة
        // فسنقوم بتعديل هذا السطر
        final stats = responseData['data'];

        setState(() {
          totalRevenue = double.tryParse(stats['total_revenue'].toString()) ?? 0.0;
          newBookings = int.tryParse(stats['new_bookings'].toString()) ?? 0;
          totalApartments = int.tryParse(stats['apartments_count'].toString()) ?? 0;
          averageRating = double.tryParse(stats['average_rating'].toString()) ?? 0.0;
          isLoading = false; // التوقف عن التحميل
        });
      } else {
        print("فشل الطلب بكود: ${response.statusCode}");
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("حدث خطأ استثنائي: $e");
      setState(() => isLoading = false); // إيقاف التحميل حتى في حالة الخطأ
    }
  }
  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_role');
    await prefs.setBool('is_logged_in', false);
    Get.offAll(() => Login());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Owner Dashboard'.tr),
        backgroundColor: Colors.brown,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: () => Get.find<ThemeController>().toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: fetchDashboardStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                isLoading
                    ? const Center(child: LinearProgressIndicator())
                    : Column(
                  children: [
                    Row(
                      children: [
                        _statCard(
                          title: 'Total Revenue'.tr,
                          value: '${totalRevenue.toStringAsFixed(2)} \$',
                          icon: Icons.attach_money,
                          color: Colors.green,
                        ),
                        _statCard(
                          title: 'New Bookings'.tr,
                          value: newBookings.toString(),
                          icon: Icons.book_online,
                          color: Colors.orange,
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        _statCard(
                          title: 'Apartments'.tr,
                          value: totalApartments.toString(),
                          icon: Icons.apartment,
                          color: Colors.blue,
                        ),
                        _statCard(
                          title: 'Reviews'.tr,
                          value: '$averageRating ★',
                          icon: Icons.star,
                          color: Colors.amber,
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 30),
                Text(
                  'Quick Actions'.tr,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                _actionTile(
                  icon: Icons.apartment,
                  title: 'My Apartments'.tr,
                  onTap: () => Get.to(() => ApartmentsListPage()),
                ),
                _actionTile(
                  icon: Icons.book_online,
                  title: 'Booking Requests'.tr,
                  onTap: () => Get.to(() => OwnerBookingsPage()),
                ),
                _actionTile(
                  icon: Icons.star,
                  title: 'Tenant Reviews'.tr,
                  onTap: () => Get.to(() => OwnerReviewsScreen()),
                ),
                _actionTile(
                  icon: Icons.account_balance_wallet,
                  title: 'Wallet'.tr,
                  onTap: () => Get.to(() => WalletPage(userId: 1)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statCard({required String title, required String value, required IconData icon, required Color color}) {
    return Expanded(
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 10),
              FittedBox(
                child: Text(
                  value,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
                ),
              ),
              const SizedBox(height: 5),
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionTile({required IconData icon, required String title, required VoidCallback onTap}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: Colors.brown),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
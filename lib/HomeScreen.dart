import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'MyBookingScreen.dart';
import 'PastBookingsScreen.dart';
import 'CanceledBookingsScreen.dart';
import 'login.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // تعريف ستايل الخط المائل المزين
    const TextStyle fancyStyle = TextStyle(
      fontFamily: 'Georgia', // أو أي خط سيريف متاح
      fontStyle: FontStyle.italic,
      fontWeight: FontWeight.bold,
      color: Color(0xFF5D4037), // بني خشبي غامق
    );

    Future<void> logout(BuildContext context) async {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      // 1. مسح البيانات المحفوظة محلياً في الموبايل
      await prefs.remove('auth_token');
      await prefs.remove('user_role');
      await prefs.setBool('is_logged_in', false);

      // 2. توجيه المستخدم لصفحة تسجيل الدخول ومسح التاريخ (لضمان عدم رجوعه بالخلف)
      Get.offAll(() => Login());

      Get.snackbar(
          "Logout".tr,
          "Logged out successfully".tr,
          backgroundColor: Colors.green,
          colorText: Colors.white
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5DC), // خلفية كريمي فاتح تليق مع البني
      appBar: AppBar(
        title: const Text(
          "Home Sanctuary",
          style: TextStyle(
              color: Colors.white,
              fontStyle: FontStyle.italic,
              fontFamily: 'Serif',
              fontWeight: FontWeight.w600
          ),
        ),
        backgroundColor: const Color(0xFF5D4037), // بني محروق
        centerTitle: true,
        elevation: 10,
        shadowColor: Colors.brown.withOpacity(0.5),
      actions: [
        IconButton(
          icon: Icon(Icons.logout),
          color: Colors.white,
          onPressed: () => logout(context),
        ),
      ],
      ),

      // 🔥 القائمة الجانبية بتصميم خشبي
      drawer: Drawer(
        child: Container(
          color: const Color(0xFFEFEBE9), // خلفية القائمة بني فاتح جداً
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(
                  color: Color(0xFF3E2723),
                  image: DecorationImage(
                    image: NetworkImage('https://www.transparenttextures.com/patterns/wood-pattern.png'), // نقش خشب خفيف
                    repeat: ImageRepeat.repeat,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.villa, color: Color(0xFFD7CCC8), size: 40),
                    SizedBox(height: 10),
                    Text(
                      "Royal Menu",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontStyle: FontStyle.italic,
                          fontFamily: 'Serif'
                      ),
                    ),
                  ],
                ),
              ),
              _buildFancyTile(context, Icons.home, "Home", null, fancyStyle),
              _buildFancyTile(context, Icons.book, "My Bookings", const MyBookingsScreen(lang: ''), fancyStyle),
              _buildFancyTile(context, Icons.history, "Past Bookings", const PastBookingsScreen(), fancyStyle),
              _buildFancyTile(context, Icons.cancel, "Canceled Bookings", const CanceledBookingsScreen(), fancyStyle),
              const Divider(color: Colors.brown),
              _buildFancyTile(context, Icons.settings, "Settings", null, fancyStyle),
            ],
          ),
        ),
      ),

      body: Container(
        // إشغال كامل الشاشة
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('lib/Living-Room-Nook-Ideas.png'), // مسار الصورة في جهازك
            fit: BoxFit.cover, // لجعل الصورة تغطي كامل الشاشة
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 400),

              // كارد الترحيب
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                decoration: BoxDecoration(
                  // تقليل الشفافية قليلاً لتظهر الخلفية من خلف الكارد بشكل جمالي
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF5D4037), width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: const Text(
                  "Welcome Home\nChoose your destination from the menu",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontStyle: FontStyle.italic,
                    fontFamily: 'Serif',
                    color: Color(0xFF3E2723),
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // دالة مساعدة لبناء العناصر بتصميم موحد
  Widget _buildFancyTile(BuildContext context, IconData icon, String title, Widget? targetScreen, TextStyle style) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF795548)),
      title: Text(title, style: style),
      onTap: () {
        Navigator.pop(context);
        if (targetScreen != null) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => targetScreen));
        }
      },
    );
  }
}
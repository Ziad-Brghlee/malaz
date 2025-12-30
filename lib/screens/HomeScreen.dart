import 'package:flutter/material.dart';
import 'MyBookingsScreen.dart';
import 'PasrBookingsScreen.dart';
import 'CanceledBookingsScreen.dart';

class HomeScreen extends StatelessWidget {
  final String lang; // اللغة

  const HomeScreen({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(lang == "ar" ? "الرئيسية" : "Home"),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.blue),
              child: Text(
                lang == "ar" ? "القائمة" : "Menu",
                style: const TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: Text(lang == "ar" ? "الرئيسية" : "Home"),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.book),
              title: Text(lang == "ar" ? "حجوزاتي" : "My Bookings"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MyBookingsScreen(lang: lang),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: Text(lang == "ar" ? "الحجوزات السابقة" : "Past Bookings"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PastBookingsScreen(lang: lang),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel),
              title: Text(
                lang == "ar" ? "الحجوزات الملغاة" : "Canceled Bookings",
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CanceledBookingsScreen(lang: lang),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: Text(lang == "ar" ? "الإعدادات" : "Settings"),
              onTap: () {},
            ),
          ],
        ),
      ),
      body: Center(
        child: Text(
          lang == "ar"
              ? "أهلاً زياد! اختر من القائمة الجانبية"
              : "Welcome Ziad! Choose from the side menu",
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}

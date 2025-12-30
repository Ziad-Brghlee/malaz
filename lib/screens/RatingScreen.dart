import 'package:flutter/material.dart';

class RatingScreen extends StatelessWidget {
  final String lang; // اللغة

  const RatingScreen({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(lang == "ar" ? "قيّم الشقة" : "Rate Apartment"),
        centerTitle: true,
      ),
      body: Center(
        child: Text(
          lang == "ar" ? "واجهة التقييم هنا" : "Rating UI here",
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
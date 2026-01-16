import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'login.dart';
import 'locale_controller.dart';

class LanguagePage extends StatelessWidget {
  LanguagePage({super.key});

  final LocaleController localeController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Language".tr,
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white
          ),),
        backgroundColor: Colors.brown,
      ),

      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Choose Language'.tr,
              style: const TextStyle(
                fontSize: 22,
                color: Color(0xFF4A3B2A),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),

            _langButton('العربية'),
            const SizedBox(height: 15),
            _langButton('English'),
          ],
        ),
      ),
    );
  }

  Widget _langButton(String text) {
    return SizedBox(
      width: 200,
      height: 45,
      child: ElevatedButton(
        onPressed: () {
          if (text == 'العربية') {
            localeController.changeLanguage('ar');
          } else {
            localeController.changeLanguage('en');
          }

          Get.off(() => Login());
        },
        child: Text(text),
      ),
    );
  }
}

// locale_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LocaleController extends GetxController {
  // متغير للغة الحالية
  var currentLang = 'en'.obs; // 'en' أو 'ar'

  // تغيير اللغة
  void changeLanguage(String lang) {
    currentLang.value = lang;
    Get.updateLocale(Locale(lang));
  }

  // تبديل اللغة (إنجليزي ↔ عربي)
  void toggleLanguage() {
    if (currentLang.value == 'ar') {
      changeLanguage('en');
    } else {
      changeLanguage('ar');
    }
  }
}
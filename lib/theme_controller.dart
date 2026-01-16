import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ThemeController extends GetxController {
  ThemeMode themeMode = ThemeMode.system;

  void changeTheme(ThemeMode mode) {
    themeMode = mode;
    update();
  }

  void toggleTheme() {
    themeMode =
    themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    update();
  }
}

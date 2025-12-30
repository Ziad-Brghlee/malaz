import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Firebase
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'screens/FilterScreen.dart';
import 'screens/MyBookingsScreen.dart';

Future<void> saveLang(String lang) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString("app_lang", lang);
}

Future<String> loadLang() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString("app_lang") ?? "ar"; // اللغة الافتراضية
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool("isDarkMode") ?? false;

  final lang = await loadLang(); // تحميل اللغة المحفوظة

  runApp(MyApp(isDark: isDark, initialLang: lang));
}

class MyApp extends StatefulWidget {
  final bool isDark;
  final String initialLang;

  const MyApp({super.key, required this.isDark, required this.initialLang});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Locale _locale;
  late bool isDark;

  @override
  void initState() {
    super.initState();
    isDark = widget.isDark;
    _locale = Locale(widget.initialLang); // ← اللغة المحفوظة
  }

  void changeLanguage(String code) async {
    setState(() {
      _locale = Locale(code);
    });
    await saveLang(code); // ← حفظ اللغة
  }

  void toggleTheme() async {
    setState(() => isDark = !isDark);
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("isDarkMode", isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // Localization
      locale: _locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Themes
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,

      // Home Screen
      home: FilterScreen(
        onChangeLang: changeLanguage,
        lang: _locale.languageCode,
        toggleTheme: toggleTheme,
        isDark: isDark,
      ),

      // Routes
      routes: {
        "/MyBookingsScreen": (context) =>
            MyBookingsScreen(lang: _locale.languageCode),
      },
    );
  }
}

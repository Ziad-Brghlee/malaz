import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Firebase
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'screens/FilterScreen.dart';
import 'screens/MyBookingsScreen.dart';
import 'screens/AllHomesScreen.dart';

// حفظ اللغة
Future<void> saveLang(String lang) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString("app_lang", lang);
}

// تحميل اللغة
Future<String> loadLang() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString("app_lang") ?? "ar";
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool("isDarkMode") ?? false;
  final lang = await loadLang();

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
    _locale = Locale(widget.initialLang);
  }

  // تغيير اللغة
  void changeLanguage(String code) async {
    setState(() {
      _locale = Locale(code);
    });
    await saveLang(code);
  }

  // تغيير الثيم
  void toggleTheme() async {
    setState(() => isDark = !isDark);
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("isDarkMode", isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // اللغة
      locale: _locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // الثيم
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,

      // شاشة البداية
      home: AllHomesScreen(
        lang: _locale.languageCode,
        onChangeLang: changeLanguage,
        toggleTheme: toggleTheme,
        isDark: isDark,
      ),

      routes: {
        "/MyBookingsScreen": (context) =>
            MyBookingsScreen(lang: _locale.languageCode),

        "/FilterScreen": (context) => FilterScreen(
          onChangeLang: changeLanguage,
          lang: _locale.languageCode,
          toggleTheme: toggleTheme,
          isDark: isDark,
        ),
      },
    );
  }
}

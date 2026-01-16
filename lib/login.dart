import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled3/OwnerDashBoard.dart';
import 'package:untitled3/signin.dart';

import 'HomeScreen.dart';
import 'LanguagePage.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';


class Login extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<Login> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _navigateToSignInScreen(BuildContext context){
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context)=>SignIn(),
      ),
    );
  }

  Future<void> saveUserToken(String token) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    await prefs.setBool('is_logged_in', true);
  }


  Future<void> saveUserRole(String role) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_role', role);
  }

  Future<void> syncFcmTokenWithDatabase(String authToken) async {
    String? fcmToken = await FirebaseMessaging.instance.getToken();

    if (fcmToken != null) {
      try {
        final response = await http.post(
          Uri.parse('http://10.0.2.2:8000/api/fcm-token'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json', // أضيفي هذا السطر ضروري جداً
            'Authorization': 'Bearer $authToken',
          },
          body: json.encode({'fcm_token': fcmToken}),
        );

        if (response.statusCode == 200) {
          print("token saved in database successfully");
        } else {
          // سيطبع لكِ هنا سبب الرفض الحقيقي من لارافل
          print("saving in database failed status: ${response.statusCode}");
          print("Response body: ${response.body}");
        }
      } catch (e) {
        print("Error syncing token: $e");
      }
    }
  }

  Future<void> loginUser(String mobile, String password) async {

    String? fcmToken = await FirebaseMessaging.instance.getToken();

    try {
      print("Trying to login with: $mobile"); // للتأكد أن الدالة بدأت

      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/login'),
        body: {'mobile': mobile, 'password': password,'fcm_token': fcmToken ?? ""},
      ).timeout(const Duration(seconds: 10)); // إضافة مهلة زمنية

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        var data = responseData['data']; // استخراج البيانات بداخل الـ key "data"

        String authToken = data['token'];
        String userRole = data['role']; // قراءة الدور القادم من السيرفر

        await saveUserToken(authToken);
        await saveUserRole(userRole); // حفظ الدور محلياً
        await syncFcmTokenWithDatabase(authToken);

        print("Login successful. Role: $userRole");

        // --- منطق التوجيه بناءً على الدور ---
        if (userRole == 'owner') {
          Get.offAll(() => OwnerDashboardPage());
        } else if (userRole == 'tenant') {
          // Get.offAll(() => TenantHomePage()); // وجهيه لصفحة المستأجر
          Get.offAll(() => HomeScreen());
          Get.snackbar("Welcome", "Logged in as Tenant");

        } else if (userRole == 'admin') {
          // Get.offAll(() => AdminDashboard()); // وجهيه لصفحة الآدمن
          Get.snackbar("Welcome", "Logged in as Admin");
        } else {
          Get.snackbar("Error", "Role not recognized");
        }
      } else {
        // في حال فشل تسجيل الدخول (مثل 401 أو 403)
        var errorData = json.decode(response.body);
        Get.snackbar(
          "Login Failed".tr,
          errorData['message'] ?? "Verify your credentials",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      // في حال وجود مشكلة في الاتصال بالسيرفر أصلاً
      print("Exception caught: $e");
      Get.snackbar(
        "Error".tr,
        "Could not connect to server. Check your internet or server IP.",
        backgroundColor: Colors.orange,
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(

        title: Text("login".tr,
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white
          ),),
        backgroundColor: Colors.brown,

        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Colors.white),
            onPressed: () {
              // الانتقال لصفحة اللغة مع إمكانية الرجوع
              Get.to(() => LanguagePage());
            },
          ),
        ],
      ),

      body:
      Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: 'Mobile Number'.tr,
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'password'.tr,
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                loginUser(
                    _usernameController.text,
                    _passwordController.text
                );
              },
              child: Text('login'.tr),
              style: FilledButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  backgroundColor: Colors.brown
              ),
            ),
            SizedBox(height: 20),
            TextButton(
              child: Text('you do not have an account? sign up'.tr
              ,style: TextStyle(color: Colors.brown, fontWeight: FontWeight.bold),),
              onPressed:()=> _navigateToSignInScreen(context),
            ),
          ],
        ),
      ),
    );
  }
}

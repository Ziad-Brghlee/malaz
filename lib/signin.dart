import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled3/OwnerDashBoard.dart';
import 'package:untitled3/login.dart';
import 'package:untitled3/main.dart'; // تأكدي أن متغير notifications معرف هنا
import 'package:http/http.dart' as http;

import 'LanguagePage.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  _SignInPageState createState() => _SignInPageState();
}

class _SignInPageState extends State<SignIn> {
  // Controllers
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _dateOfBirthController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();

  String? selectedRole;
  File? _selectedIdImage;
  File? _selected_profile_Image;
  final ImagePicker _picker = ImagePicker();

  // --- دالة التنبيه ---
  void showNotification() {
    notifications.show(
      0,
      'Success'.tr,
      'Sign up successful!'.tr,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'channel_id',
          'channel_name',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  // --- وظائف اختيار صورة الهوية ---
  Future<void> _pickIdImageFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _selectedIdImage = File(image.path));
    }
  }

  Future<void> _takeIdPhotoWithCamera() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() => _selectedIdImage = File(image.path));
    }
  }

  void _showIdPickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(leading: Icon(Icons.image), title: Text("Gallery"), onTap: () { Navigator.pop(context); _pickIdImageFromGallery(); }),
            ListTile(leading: Icon(Icons.camera), title: Text("Camera"), onTap: () { Navigator.pop(context); _takeIdPhotoWithCamera(); }),
          ],
        ),
      ),
    );
  }

  // --- وظائف اختيار صورة البروفايل ---
  Future<void> _pickProfileImageFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _selected_profile_Image = File(image.path));
    }
  }

  Future<void> _takeProfilePhotoWithCamera() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() => _selected_profile_Image = File(image.path));
    }
  }

  void _showProfilePickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(leading: Icon(Icons.image), title: Text("Gallery"), onTap: () { Navigator.pop(context); _pickProfileImageFromGallery(); }),
            ListTile(leading: Icon(Icons.camera), title: Text("Camera"), onTap: () { Navigator.pop(context); _takeProfilePhotoWithCamera(); }),
          ],
        ),
      ),
    );
  }

  // --- دالة التسجيل ---
  Future<void> _signUp() async {
    if (_firstNameController.text.isEmpty || _emailController.text.isEmpty || selectedRole == null) {
      Get.snackbar("wrong", "fill all info ");
      return;
    }


    try {

      String? fcmToken = await FirebaseMessaging.instance.getToken();
      print("My FCM Token: $fcmToken");

      var url = Uri.parse('http://10.0.2.2:8000/api/register');
      var request = http.MultipartRequest('POST', url);
      request.headers.addAll({
        'Accept': 'application/json',
      });

      request.fields['first_name'] = _firstNameController.text;
      request.fields['last_name'] = _lastNameController.text;
      request.fields['email'] = _emailController.text;
      request.fields['password'] = _passwordController.text;
      request.fields['mobile'] = _mobileController.text;
      request.fields['date_of_birth'] = _dateOfBirthController.text;
      request.fields['role'] = selectedRole!;

      if (fcmToken != null) {
        request.fields['fcm_token'] = fcmToken;
      }

      if (_selectedIdImage != null) {
        request.files.add(await http.MultipartFile.fromPath('id_image', _selectedIdImage!.path));
      }

      if (_selected_profile_Image != null) {
        request.files.add(await http.MultipartFile.fromPath('profile_image', _selected_profile_Image!.path));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        showNotification();
        Get.offAll(() => Login());
        Get.snackbar("success", "signing up successful, please wait for admin approval");
      } else {
        Get.snackbar("wrong", "signing up fail: ${response.body}");
        print("${response.body}");
      }
    } catch (e) {
      Get.snackbar("fail", "connection error: $e");
    }
  }

  void _navigateToLogInScreen(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => Login()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Sign Up".tr, style: TextStyle(fontWeight: FontWeight.bold)),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // صورة الهوية
            GestureDetector(
              onTap: () => _showIdPickerOptions(context), // تم الإصلاح هنا
              child: Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[200], borderRadius: BorderRadius.circular(60),
                  border: Border.all(color: Colors.brown, width: 2),
                ),
                child: _selectedIdImage == null
                    ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.add_a_photo, size: 40, color: Colors.brown),
                  Text('ID Photo'.tr, style: TextStyle(color: Colors.brown, fontSize: 12)),
                ])
                    : ClipRRect(borderRadius: BorderRadius.circular(60), child: Image.file(_selectedIdImage!, fit: BoxFit.cover)),
              ),
            ),
            SizedBox(height: 20),

            TextField(controller: _firstNameController, decoration: InputDecoration(labelText: 'First Name'.tr, border: OutlineInputBorder())),
            SizedBox(height: 16),
            TextField(controller: _lastNameController, decoration: InputDecoration(labelText: 'Last Name'.tr, border: OutlineInputBorder())),
            SizedBox(height: 16),
            TextField(controller: _dateOfBirthController, decoration: InputDecoration(labelText: 'Date of Birth'.tr, border: OutlineInputBorder())),
            SizedBox(height: 16),
            TextField(controller: _emailController, decoration: InputDecoration(labelText: 'Email'.tr, border: OutlineInputBorder())),
            SizedBox(height: 16),
            TextField(controller: _passwordController, obscureText: true, decoration: InputDecoration(labelText: 'Password'.tr, border: OutlineInputBorder())),
            SizedBox(height: 16),
            TextField(controller: _mobileController, decoration: InputDecoration(labelText: 'Mobile'.tr, border: OutlineInputBorder())),
            SizedBox(height: 16),

            DropdownButtonFormField<String>(
              decoration: InputDecoration(labelText: 'Role'.tr, border: OutlineInputBorder()),
              value: selectedRole,
              items: ['admin', 'tenant', 'owner'].map((role) => DropdownMenuItem(value: role, child: Text(role.tr))).toList(),
              onChanged: (value) => setState(() => selectedRole = value),
            ),
            SizedBox(height: 16),

            // صورة البروفايل
            GestureDetector(
              onTap: () => _showProfilePickerOptions(context), // تم الإصلاح هنا
              child: Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[200], borderRadius: BorderRadius.circular(60),
                  border: Border.all(color: Colors.brown, width: 2),
                ),
                child: _selected_profile_Image == null
                    ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.person_add, size: 40, color: Colors.brown),
                  Text('Profile Photo'.tr, style: TextStyle(color: Colors.brown, fontSize: 12)),
                ])
                    : ClipRRect(borderRadius: BorderRadius.circular(60), child: Image.file(_selected_profile_Image!, fit: BoxFit.cover)),
              ),
            ),
            SizedBox(height: 30),

            ElevatedButton(
              onPressed: _signUp,
              style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 50), backgroundColor: Colors.brown),
              child: Text('Sign Up'.tr, style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
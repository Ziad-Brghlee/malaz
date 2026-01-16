import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'ApartmentService.dart';

class OwnerReviewsScreen extends StatefulWidget {
  const OwnerReviewsScreen({super.key});

  @override
  State<OwnerReviewsScreen> createState() => _OwnerReviewsScreenState();
}

class _OwnerReviewsScreenState extends State<OwnerReviewsScreen> {
  List apartments = [];
  List reviews = [];
  String? selectedApartmentId;
  bool loading = false;
  bool apartmentsLoading = true; // حالة تحميل القائمة المنسدلة

  final String baseUrl = "http://10.0.2.2:8000/api";

  @override
  void initState() {
    super.initState();
    // 🚀 الخطوة الأهم: استدعاء جلب الشقق فور تشغيل الشاشة
    fetchApartments();
  }

  // جلب شقق المالك لتعبئة الـ Dropdown
  Future<void> fetchApartments() async {
    setState(() => apartmentsLoading = true);
    try {
      String? token = await ApartmentService.getToken();
      final response = await http.get(
        Uri.parse("$baseUrl/apartments"),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        setState(() {
          // جلب المصفوفة من داخل data
          apartments = responseData['data'] ?? [];
          apartmentsLoading = false;
        });
      } else {
        setState(() => apartmentsLoading = false);
        Get.snackbar("خطأ", "فشل جلب قائمة الشقق: ${response.statusCode}");
      }
    } catch (e) {
      setState(() => apartmentsLoading = false);
      print("Error: $e");
    }
  }

  // جلب تقييمات الشقة المختارة
  Future<void> fetchReviews(String apartmentId) async {
    setState(() {
      loading = true;
      reviews = [];
    });

    try {
      String? token = await ApartmentService.getToken();
      final response = await http.get(
        Uri.parse("$baseUrl/reviews?apartment_id=$apartmentId"),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        setState(() {
          reviews = responseData['data'] ?? [];
          loading = false;
        });
      } else {
        setState(() => loading = false);
      }
    } catch (e) {
      setState(() => loading = false);
      print("Error fetching reviews: $e");
    }
  }

  Widget buildStars(int rating) {
    return Row(
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star : Icons.star_border,
          color: Colors.amber,
          size: 18,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("tenant reviews".tr),
        backgroundColor: Colors.brown,
        actions: [
          IconButton(onPressed: fetchApartments, icon: Icon(Icons.refresh))
        ],
      ),
      body: apartmentsLoading
          ? Center(child: CircularProgressIndicator()) // مؤشر تحميل القائمة
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // القائمة المنسدلة
            DropdownButtonFormField<String>(
              value: selectedApartmentId,
              hint: Text("choose flat".tr),
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              items: apartments.map<DropdownMenuItem<String>>((apartment) {
                return DropdownMenuItem(
                  value: apartment['id'].toString(),
                  child: Text(apartment['title'] ?? 'No Title'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => selectedApartmentId = value);
                if (value != null) fetchReviews(value);
              },
            ),

            const SizedBox(height: 20),

            if (loading)
              const Center(child: CircularProgressIndicator()),

            if (!loading && reviews.isEmpty && selectedApartmentId != null)
              Center(child: Text("No reviews for this flat".tr)),

            if (!loading && reviews.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: reviews.length,
                  itemBuilder: (context, index) {
                    final review = reviews[index];
                    return Card(
                      margin: EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.brown[100],
                          child: Icon(Icons.person, color: Colors.brown),
                        ),
                        title: Text(
                          review['user']['full_name'] ?? 'Unknown User',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildStars(review['rating'] ?? 0),
                            SizedBox(height: 4),
                            Text(review['comment'] ?? ''),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:untitled3/AddEditApartmentPage.dart';
import 'package:untitled3/OwnerReviewScreen.dart';
import 'package:untitled3/WalletPage.dart';
import '../models/apartment.dart';
import 'ApartmentService.dart';

class ApartmentsListPage extends StatefulWidget {
  @override
  _ApartmentsListPageState createState() => _ApartmentsListPageState();
}

class _ApartmentsListPageState extends State<ApartmentsListPage> {
  List<Apartment> apartments = [];
  List<Apartment> filteredApartments = [];
  bool isLoading = false;
  bool showFilters = false;

  //
  String? selectedProvince;
  String? selectedCity;
  double minPrice = 0;
  double maxPrice = 5000;
  List<String> selectedFeatures = [];
  String status = 'available';

  bool _isLoading = true;
  // we bring them from back end tabark
  final List<String> provinces = ['Damascus','Draa','aleppo','Hama'];
  final List<String> cities = ['ebtta','Hrak','Mazza','Souk'];
  final List<String> features = ['pool','lift','balcony'];

  @override
  void initState() {
    super.initState();
    _fetchApartments(); //
  }

  //
  Future<void> _fetchApartments() async {
    print("--- بدأت عملية جلب البيانات ---"); // إضافة طباعة للتأكد أن الدالة تعمل
    setState(() => isLoading = true);
    try {
      List<Apartment> data = await ApartmentService.getApartments();
      print("عدد الشقق المستلمة: ${data.length}"); // طباعة العدد
      setState(() {
        apartments = data;
        filteredApartments = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      print("خطأ أثناء الجلب (Fetch Error): $e"); // هنا سيظهر الخطأ إن وجد
    }
  }
  void applyFilters() async {
    setState(() => isLoading = true);
    try {
      // طلب البيانات من السيرفر مع إرسال القيم المحددة في الواجهة
      List<Apartment> data = await ApartmentService.getApartments(
        province: selectedProvince,
        city: selectedCity,
        minPrice: minPrice,
        maxPrice: maxPrice,
      );

      setState(() {
        filteredApartments = data;
        isLoading = false;
        showFilters = false; // إغلاق قائمة الفلاتر بعد التطبيق
      });
    } catch (e) {
      setState(() => isLoading = false);
      Get.snackbar("Error", "فشل تطبيق الفلتر");
    }
  }
  void resetFilters() async {
    setState(() {
      selectedProvince = null;
      selectedCity = null;
      minPrice = 0;
      maxPrice = 5000;
      selectedFeatures.clear();
      showFilters = false;
      isLoading = true; // إظهار مؤشر التحميل أثناء الجلب
    });

    try {
      // جلب البيانات بدون تمرير أي بارامترات (يرجع الكل)
      List<Apartment> data = await ApartmentService.getApartments();

      setState(() {
        apartments = data;
        filteredApartments = data;
        isLoading = false;
      });

      Get.snackbar("إعادة ضبط", "تم استرجاع كافة الشقق المتاحة");
    } catch (e) {
      setState(() => isLoading = false);
      print("Reset Error: $e");
    }
  }

  void goToOwnerReviews(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const OwnerReviewsScreen(),
      ),
    );
  }


  void _goToWallet() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WalletPage(
          userId: 1, // هنا ضع معرف المستخدم الفعلي الذي تحصل عليه من النظام
          isAdmin: false, // هنا ضع قيمة isAdmin بناءً على صلاحيات المستخدم
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My apartments'.tr,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.brown,
        actions: [
          IconButton(
              icon: Icon(Icons.refresh),
              onPressed: () {
                // هنا تستدعين الدالة التي تجلب البيانات من السيرفر
                _fetchApartments();
                Get.snackbar("تحديث", "تم تحديث البيانات");
              },
            ),

          IconButton(
            icon: const Icon(
              Icons.star,
              color: Colors.amber,
              size: 30,
            ),
            tooltip: "reviews".tr,
            onPressed: () => goToOwnerReviews(context),
          ),


          IconButton(
            icon: Icon(
              showFilters ? Icons.filter_alt_off : Icons.filter_alt,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() => showFilters = !showFilters);
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddEditApartmentPage(),
            ),
          );
          if (result == true) {
            _fetchApartments();
          }
        },
        icon: Icon(Icons.add, color: Colors.white),
        label: Text(
          'add new flat'.tr,
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.brown,
      ),

      body: Column(
        children: [
          // قسم الفلاتر (قابل للطي)
          if (showFilters) _buildFiltersSection(),

          // عداد النتائج

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'output: ${filteredApartments.length}'.tr,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),
                if (filteredApartments.length != apartments.length)
                  TextButton(
                    onPressed: resetFilters,
                    child: Text(
                      'show all'.tr,
                      style: TextStyle(color: Colors.brown),
                    ),
                  ),
              ],
            ),
          ),

          // قسم القائمة
          Expanded(
            child: filteredApartments.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.apartment,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 20),

                  Text(
                    'no flats'.tr,
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'change filters'.tr,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              itemCount: filteredApartments.length,
              itemBuilder: (context, index) {
                return _buildApartmentCard(filteredApartments[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Card(
      margin: EdgeInsets.all(10),
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'output'.tr,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () => setState(() => showFilters = false),
                ),
              ],
            ),

            SizedBox(height: 15),

            // فلتر المحافظة
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'province'.tr,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                prefixIcon: Icon(Icons.location_city),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              value: selectedProvince,
              isExpanded: true,
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text('all provinces'.tr),
                ),
                ...provinces.map((province) {
                  return DropdownMenuItem(
                    value: province,
                    child: Text(province),
                  );
                }).toList(),
              ],
              onChanged: (value) {
                setState(() => selectedProvince = value);
              },
            ),

            SizedBox(height: 15),

            // فلتر المدينة
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'city'.tr,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                prefixIcon: Icon(Icons.location_on),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              value: selectedCity,
              isExpanded: true,
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text('All cities'.tr),
                ),
                ...cities.map((city) {
                  return DropdownMenuItem(
                    value: city,
                    child: Text(city),
                  );
                }).toList(),
              ],

              onChanged: (value) {
                setState(() => selectedCity = value);
              },
            ),

            SizedBox(height: 20),

            // فلتر السعر
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Price'.tr,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(
                  'from $minPrice to $maxPrice dollar '.tr,
                  style: TextStyle(color: Colors.grey[600]),
                ),
                RangeSlider(
                  values: RangeValues(minPrice, maxPrice),
                  min: 0,
                  max: 10000,
                  divisions: 20,
                  labels: RangeLabels(
                    '${minPrice.round()}',
                    '${maxPrice.round()}',
                  ),
                  onChanged: (values) {
                    setState(() {
                      minPrice = values.start;
                      maxPrice = values.end;
                    });
                  },
                ),
              ],
            ),

            SizedBox(height: 15),

            // فلتر المميزات
            Text('features :'.tr, style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: features.map((feature) {
                return ChoiceChip(
                  label: Text(feature),
                  selected: selectedFeatures.contains(feature),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        selectedFeatures.add(feature);
                      } else {
                        selectedFeatures.remove(feature);
                      }
                    });
                  },
                  selectedColor: Colors.blue[100],
                  backgroundColor: Colors.grey[100],
                  labelStyle: TextStyle(
                    color: selectedFeatures.contains(feature)
                        ? Colors.brown
                        : Colors.grey[700],
                  ),
                );
              }).toList(),
            ),

            SizedBox(height: 25),

            // أزرار التطبيق
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: applyFilters,
                    icon: Icon(Icons.check, color: Colors.white),
                    label: Text(
                      'filter'.tr,
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 15),
                      backgroundColor: Colors.brown,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _goToWallet  ,
                    icon: Icon(Icons.check, color: Colors.white),
                    label: Text(
                      'Go to Wallet'.tr,
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 15),
                      backgroundColor: Colors.brown,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: resetFilters,
                    icon: Icon(Icons.refresh),
                    label: Text('reset'.tr),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 15),
                      side: BorderSide(color: Colors.grey),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApartmentCard(Apartment apartment) {
    return Card(
      margin: EdgeInsets.only(bottom: 15, left: 5, right: 5),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddEditApartmentPage(apartment: apartment),
            ),
          );
        },
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // صورة الشقة
              Container(
                width: 120,
                height: 120,
                clipBehavior: Clip.antiAlias, // لقص الزوايا
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
                child: Image.network(
                  apartment.images.isNotEmpty
                      ? (apartment.images.first.startsWith('http')
                      ? apartment.images.first
                      : "http://10.0.2.2:8000/storage/${apartment.images.first}")
                      : 'https://via.placeholder.com/150',
                  fit: BoxFit.cover,
                  // هنا ميزة Image.network في التعامل مع الأخطاء:
                  errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image, size: 50),
                ),
              ),

              SizedBox(width: 15),

              // تفاصيل الشقة
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            apartment.title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.brown, size: 20),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    AddEditApartmentPage(apartment: apartment),

                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    SizedBox(height: 5),

                    Row(
                      children: [
                        Icon(Icons.location_on, size: 16, color: Colors.grey),
                        SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '${apartment.city} - ${apartment.province}',
                            style: TextStyle(color: Colors.grey[600]),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 5),

                    Row(
                      children: [
                        Icon(Icons.attach_money, size: 16, color: Colors.brown),
                        SizedBox(width: 5),
                        Text(
                          '${apartment.price}dollar '.tr,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.brown,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 8),

                    // المميزات
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: apartment.features.take(3).map((feature) {
                        return Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.brown, width: 1),
                          ),
                          child: Text(
                            feature,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.brown,
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    SizedBox(height: 8),

                    // حالة الشقة
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: apartment.status == 'available'.tr
                                ? Colors.green[50]
                                : Colors.orange[50],
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: apartment.status == 'available'.tr
                                  ? Colors.green.shade100
                                  : Colors.orange.shade100,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                apartment.status == 'available'.tr
                                    ? Icons.check_circle
                                    : Icons.do_not_disturb_on,
                                size: 14,
                                color: apartment.status == 'available'.tr
                                    ? Colors.brown
                                    : Colors.white,
                              ),
                              SizedBox(width: 5),
                              Text(
                                apartment.status == 'available'.tr ? 'available'.tr : 'unavailable'.tr,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: apartment.status == 'available'.tr
                                      ? Colors.brown
                                      : Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Text(
                          'number  ${apartment.id}'.tr,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
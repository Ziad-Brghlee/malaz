import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../models/apartment.dart';
import 'ApartmentService.dart';

class AddEditApartmentPage extends StatefulWidget {
  final Apartment? apartment;

  AddEditApartmentPage({this.apartment});

  @override
  _AddEditApartmentPageState createState() => _AddEditApartmentPageState();
}

class _AddEditApartmentPageState extends State<AddEditApartmentPage> {
  final _formKey = GlobalKey<FormState>();

  // متغيرات النموذج
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _locationController;
  late TextEditingController _provinceController;
  late TextEditingController _cityController;

  // أضيفي هذه المتغيرات في بداية الكلاس _AddEditApartmentPageState
  List<File> _pickedImageFiles = []; // لتخزين الصور المختارة من الجهاز
  bool _isLoading = false;

  // دالة بسيطة لاختيار الصور (أضيفيها للكلاس)
  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();

    if (images.isNotEmpty) {
      setState(() {
        _pickedImageFiles = images.map((xfile) => File(xfile.path)).toList();
      });
    }
  }

  String _status = 'available';
  List<String> _selectedFeatures = [];
  List<String> _images = [];

  final List<String> _featuresList = [
    'pool',
    'balcony',
    'garden',
    'lift',
  ];

  @override
  void initState() {
    super.initState();

    // تهيئة المتحكمات
    _titleController =
        TextEditingController(text: widget.apartment?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.apartment?.description ?? '');
    _priceController =
        TextEditingController(text: widget.apartment?.price?.toString() ?? '');
    // _locationController =
    //     TextEditingController(text: widget.apartment?.location ?? '');
    _provinceController =
        TextEditingController(text: widget.apartment?.province ?? '');
    _cityController =
        TextEditingController(text: widget.apartment?.city ?? '');

    if (widget.apartment != null) {
      _status = widget.apartment!.status;
      _selectedFeatures = List.from(widget.apartment!.features);
      _images = List.from(widget.apartment!.images);
    }
  }
// داخل كلاس _AddEditApartmentPageState

  Future<void> _saveApartment() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // تجهيز البيانات
      Apartment apartmentData = Apartment(
        id: widget.apartment?.id, // مهم جداً: إذا كان null سيعرف السيرفس أنها إضافة
        title: _titleController.text,
        description: _descriptionController.text,
        price: double.parse(_priceController.text),
        province: _provinceController.text,
        city: _cityController.text,
        //location: _locationController.text,
        features: _selectedFeatures,
        status: _status,
        images: [],
      );

      try {
        bool success;

        // الشرط الجوهري: إذا كان widget.apartment ليس null فهذا يعني "تعديل"
        if (widget.apartment != null) {
          print("جاري التعديل للشقة رقم: ${widget.apartment!.id}");
          success = await ApartmentService.updateApartment(apartmentData, _pickedImageFiles);
        } else {
          print("جاري إضافة شقة جديدة");
          success = await ApartmentService.addApartment(apartmentData, _pickedImageFiles);
        }

        if (success) {
          Get.snackbar("نجاح", "تمت العملية بنجاح", backgroundColor: Colors.green);
          Navigator.pop(context, true); // إرسال true لتحديث القائمة
        } else {
          Get.snackbar("فشل", "السيرفر رفض الطلب، تأكد من البيانات", backgroundColor: Colors.red);
        }
      } catch (e) {
        print("Error: $e");
        Get.snackbar("خطأ", "حدث خطأ غير متوقع", backgroundColor: Colors.orange);
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  void _confirmDelete(BuildContext context) {
    Get.defaultDialog(
      title: "حذف الشقة",
      middleText: "هل أنت متأكد من رغبتك في حذف هذه الشقة؟ لا يمكن التراجع عن هذا الإجراء.",
      textConfirm: "نعم، احذف",
      textCancel: "إلغاء",
      confirmTextColor: Colors.white,
      onConfirm: () async {
        Get.back(); // إغلاق الدايلوج
        setState(() => _isLoading = true);

        bool success = await ApartmentService.deleteApartment(widget.apartment!.id!);

        if (success) {
          Get.snackbar("نجاح", "تم حذف الشقة بنجاح", backgroundColor: Colors.green, colorText: Colors.white);
          Navigator.pop(context, true); // العودة للخلف مع تحديث القائمة
        } else {
          Get.snackbar("خطأ", "فشل حذف الشقة، حاول مجدداً", backgroundColor: Colors.red, colorText: Colors.white);
        }

        setState(() => _isLoading = false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.brown,
        // تم دمج العناوين والأزرار في AppBar واحد صحيح
        title: Text(
          widget.apartment == null ? 'add new flat'.tr : 'flat update'.tr,
        ),
        centerTitle: true,
        actions: [
          // إظهار زر الحذف فقط عند التعديل (إذا كانت الشقة موجودة)
          if (widget.apartment != null)
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDelete(context),
            ),
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _saveApartment,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // عنوان العقار
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'flat address'.tr,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'please enter flat address'.tr;
                  }
                  return null;
                },
              ),

              SizedBox(height: 20),

              // وصف العقار
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'description'.tr,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'please enter flat description'.tr;
                  }
                  return null;
                },
              ),

              SizedBox(height: 20),

              // السعر
              TextFormField(
                controller: _priceController,
                decoration: InputDecoration(
                  labelText: 'price with dollar'.tr,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'please add price'.tr;
                  }
                  if (double.tryParse(value) == null) {
                    return 'enter correct value'.tr;
                  }
                  return null;
                },
              ),

              SizedBox(height: 20),

              Row(
                children: [
                  // المحافظة
                  Expanded(
                    child: TextFormField(
                      controller: _provinceController,
                      decoration: InputDecoration(
                        labelText: 'province'.tr,
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_city),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'enter province'.tr;
                        }
                        return null;
                      },
                    ),
                  ),

                  SizedBox(width: 10),

                  // المدينة
                  Expanded(
                    child: TextFormField(
                      controller: _cityController,
                      decoration: InputDecoration(
                        labelText: 'city'.tr,
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'enter city'.tr;
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              //SizedBox(height: 20),

              // العنوان التفصيلي
              // TextFormField(
              //   controller: _locationController,
              //   decoration: InputDecoration(
              //     labelText: 'location'.tr,
              //     border: OutlineInputBorder(),
              //     prefixIcon: Icon(Icons.map),
              //   ),
              // ),

              SizedBox(height: 25),

              // أضيفي هذا الكود داخل الـ Column في الـ build
              Text(
                'flat images:'.tr,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _pickImages,
                icon: Icon(Icons.photo_library),
                label: Text('choose images'.tr),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[200], foregroundColor: Colors.black),
              ),
// عرض عدد الصور المختارة إن وجدت
              if (_pickedImageFiles.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text('${_pickedImageFiles.length} images selected'),
                ),
              SizedBox(height: 25),

              // حالة العقار
              Text(
                'flat status'.tr,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),

              Row(
                children: [
                  Expanded(
                    child: RadioListTile(
                      title: Text('available'.tr,
                          style: TextStyle(color: Colors.brown)),
                      value: 'available',
                      groupValue: _status,
                      onChanged: (value) {
                        setState(() => _status = value.toString());
                      },
                    ),
                  ),
                  Expanded(
                    child: RadioListTile(
                      title: Text('booked'.tr,
                          style: TextStyle(color: Colors.brown)),
                      value: 'booked',
                      groupValue: _status,
                      onChanged: (value) {
                        setState(() => _status = value.toString());
                      },
                    ),
                  ),
                ],
              ),

              SizedBox(height: 20),

              // المميزات
              Text(
                'features:'.tr,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _featuresList.map((feature) {
                  return FilterChip(
                    label: Text(feature),
                    selected: _selectedFeatures.contains(feature),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedFeatures.add(feature);
                        } else {
                          _selectedFeatures.remove(feature);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              SizedBox(height: 25),

              // أزرار الحفظ والإلغاء
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveApartment,
                      icon: Icon(Icons.save),
                      label: Text(
                        widget.apartment == null
                            ? 'save flat'.tr
                            : 'flat update'.tr,
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 15),
                        backgroundColor: Colors.brown,
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.cancel),
                      label: Text('cancel'.tr),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'BookingData.dart';

class EditBookingScreen extends StatefulWidget {
  final String oldName;
  final String oldDate;
  final int oldDurationValue;
  final double price;
  final String durationType;
  final String lang; // اللغة

  const EditBookingScreen({
    super.key,
    required this.oldName,
    required this.oldDate,
    required this.oldDurationValue,
    required this.price,
    required this.durationType,
    required this.lang,
  });

  @override
  State<EditBookingScreen> createState() => _EditBookingScreenState();
}

class _EditBookingScreenState extends State<EditBookingScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _dateController;
  late int _durationValue;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.oldName);
    _dateController = TextEditingController(text: widget.oldDate);
    _durationValue = widget.oldDurationValue;
  }

  Future<void> addNotification(String status) async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList('notifications') ?? [];

    final newNotif = {
      "title": widget.lang == "ar" ? "تم تعديل الحجز" : "Booking Updated",
      "message": widget.lang == "ar"
          ? "تم $status الحجز الخاص بك"
          : "Your booking was $status",
      "timestamp": DateTime.now().toIso8601String(),
    };

    rawList.add(jsonEncode(newNotif));
    await prefs.setStringList('notifications', rawList);
  }

  @override
  Widget build(BuildContext context) {
    final String unitLabel = widget.lang == "ar"
        ? (widget.durationType == "Months" ? "شهر" : "يوم")
        : widget.durationType;
    final int maxUnits = widget.durationType == "Months" ? 24 : 30;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lang == "ar" ? "تعديل الحجز" : "Edit Booking"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: widget.lang == "ar" ? "الاسم" : "Name",
                  border: const OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.isEmpty
                    ? (widget.lang == "ar"
                        ? "أدخل الاسم"
                        : "Enter the name")
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dateController,
                decoration: InputDecoration(
                  labelText:
                      widget.lang == "ar" ? "تاريخ الحجز" : "Booking Date",
                  border: const OutlineInputBorder(),
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (pickedDate != null) {
                    _dateController.text =
                        "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
                  }
                },
                validator: (value) => value == null || value.isEmpty
                    ? (widget.lang == "ar"
                        ? "اختر التاريخ"
                        : "Select a date")
                    : null,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(widget.lang == "ar"
                      ? "عدد $unitLabel:"
                      : "Number of $unitLabel:"),
                  DropdownButton<int>(
                    value: _durationValue,
                    items: List.generate(maxUnits, (index) => index + 1)
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text("$e $unitLabel"),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _durationValue = value ?? 1;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final double totalPrice =
                        widget.price * _durationValue;

                    await addNotification(
                        widget.lang == "ar" ? "تم تعديله" : "modified");

                    Navigator.pop(
                      context,
                      BookingData(
                        name: _nameController.text,
                        date: _dateController.text,
                        duration: _durationValue,
                        totalPrice: totalPrice,
                      ),
                    );
                  }
                },
                child: Text(widget.lang == "ar"
                    ? "حفظ التعديلات"
                    : "Save Changes"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
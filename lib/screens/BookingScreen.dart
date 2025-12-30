import 'package:flutter/material.dart';

class BookingScreen extends StatefulWidget {
  final double price;
  final String durationType;
  final String apartmentId;
  final String apartmentName;
  final String lang;

  final String ownerName;
  final String ownerPhone;
  final String ownerId; // 🔥 أضفنا ownerId

  const BookingScreen({
    super.key,
    required this.price,
    required this.durationType,
    required this.apartmentId,
    required this.apartmentName,
    required this.lang,
    required this.ownerName,
    required this.ownerPhone,
    required this.ownerId, // 🔥 أضفنا ownerId
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  int _durationValue = 1;

  @override
  Widget build(BuildContext context) {
    final String unitLabel = widget.lang == "ar"
        ? (widget.durationType == "Months" ? "شهر" : "يوم")
        : widget.durationType;

    final int maxUnits = widget.durationType == "Months" ? 24 : 30;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lang == "ar" ? "الحجز" : "Booking"),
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
                validator: (value) =>
                    value == null || value.isEmpty
                        ? (widget.lang == "ar"
                            ? "أدخل اسمك"
                            : "Enter your name")
                        : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _dateController,
                decoration: InputDecoration(
                  labelText: widget.lang == "ar"
                      ? "تاريخ الحجز"
                      : "Booking Date",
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
                validator: (value) =>
                    value == null || value.isEmpty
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
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final double totalPrice =
                        widget.price * _durationValue;

                    final DateTime startDate =
                        DateTime.parse(_dateController.text);

                    DateTime endDate;

                    if (widget.durationType == "Months") {
                      int newYear = startDate.year +
                          ((startDate.month - 1 + _durationValue) ~/ 12);
                      int newMonth =
                          ((startDate.month - 1 + _durationValue) % 12) + 1;

                      endDate = DateTime(newYear, newMonth, startDate.day);
                    } else {
                      endDate =
                          startDate.add(Duration(days: _durationValue));
                    }

                    Navigator.pop(context, {
                      "name": _nameController.text,
                      "start date": _dateController.text,
                      "End date":
                          "${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}",
                      "duration": _durationValue,
                      "pricePerUnit": widget.price,
                      "durationType": widget.durationType,
                      "totalPrice": totalPrice,
                      "apartmentId": widget.apartmentId,
                      "apartmentName": widget.apartmentName,
                      "ownerName": widget.ownerName,
                      "ownerPhone": widget.ownerPhone,

                      "ownerId": widget.ownerId, // 🔥 مهم جداً للشات

                      "isNewBooking": true,
                    });
                  }
                },
                child: Text(widget.lang == "ar"
                    ? "تأكيد الحجز"
                    : "Confirm Booking"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
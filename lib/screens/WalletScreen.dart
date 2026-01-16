import 'package:flutter/material.dart';
import '../services/WalletService.dart';

class WalletScreen extends StatefulWidget {
  final String lang;

  const WalletScreen({super.key, required this.lang});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double balance = 0;
  final controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() async {
    balance = await WalletService.loadBalance();
    setState(() {});
  }

  void addMoney() async {
    double amount = double.tryParse(controller.text) ?? 0;
    if (amount > 0) {
      await WalletService.addBalance(amount);
      load();
      controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = widget.lang == "ar";

    return Scaffold(
      appBar: AppBar(title: Text(isArabic ? "المحفظة" : "Wallet")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              "${isArabic ? 'الرصيد الحالي' : 'Current Balance'}: $balance \$",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: isArabic ? "أدخل المبلغ" : "Enter amount",
                border: const OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: addMoney,
              child: Text(isArabic ? "إضافة رصيد" : "Add Balance"),
            ),
          ],
        ),
      ),
    );
  }
}

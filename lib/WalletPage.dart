import 'package:flutter/material.dart';
import 'package:get/get.dart'; // لاستخدام tr

class WalletPage extends StatefulWidget {
  final int userId;
  final bool isAdmin;

  const WalletPage({
    Key? key,
    required this.userId,
    this.isAdmin = false,
  }) : super(key: key);

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  double balance = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  Future<void> _loadBalance() async {
    // GET /wallet/balance/{userId}
    await Future.delayed(Duration(seconds: 1));

    setState(() {
      balance = 10000; // من API
      isLoading = false;
    });
  }

  void _deposit() {
    showDialog(
      context: context,
      builder: (_) => _DepositDialog(
        onSubmit: (amount) async {
          // POST /admin/wallet/deposit/{userId}
          await _loadBalance();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Wallet'.tr),
        backgroundColor: Colors.brown,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Center(
        child: Card(
          elevation: 5,
          margin: EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.account_balance_wallet,
                    size: 60, color: Colors.brown),
                SizedBox(height: 15),
                Text('Current Balance'.tr,
                    style: TextStyle(color: Colors.grey)),
                SizedBox(height: 10),
                Text(
                  '$balance \$',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
                if (widget.isAdmin) ...[
                  SizedBox(height: 25),
                  ElevatedButton.icon(
                    onPressed: _deposit,
                    icon: Icon(Icons.add),
                    label: Text('Deposit'.tr),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.brown,
                      padding:
                      EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                    ),
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DepositDialog extends StatefulWidget {
  final Function(double) onSubmit;

  const _DepositDialog({required this.onSubmit});

  @override
  State<_DepositDialog> createState() => _DepositDialogState();
}

class _DepositDialogState extends State<_DepositDialog> {
  final controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Deposit Amount'.tr),
      content: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Amount'.tr,
          prefixIcon: Icon(Icons.attach_money),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'.tr),
        ),
        ElevatedButton(
          onPressed: () {
            final amount = double.tryParse(controller.text);
            if (amount != null && amount > 0) {
              widget.onSubmit(amount);
              Navigator.pop(context);
            }
          },
          child: Text('Deposit'.tr),
        ),
      ],
    );
  }
}

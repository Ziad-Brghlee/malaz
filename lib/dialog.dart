import 'package:flutter/material.dart';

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
      title: Text('Deposit Amount'),
      content: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Amount',
          prefixIcon: Icon(Icons.attach_money),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final amount = double.tryParse(controller.text);
            if (amount != null && amount > 0) {
              widget.onSubmit(amount);
              Navigator.pop(context);
            }
          },
          child: Text('Deposit'),
        ),
      ],
    );
  }
}

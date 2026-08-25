import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/BookingService.dart';
import '../../service/WalletService.dart';

class AdminFinanceController extends StatefulWidget {
  const AdminFinanceController({super.key});

  @override
  State<AdminFinanceController> createState() => _AdminFinanceControllerState();
}

class _AdminFinanceControllerState extends State<AdminFinanceController> {
  final _bookingIdController = TextEditingController();
  final _userIdController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Financial Management')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Process Refund'),
            _buildRefundCard(),
            const SizedBox(height: 32),
            _buildSectionTitle('Wallet Adjustment (Manual)'),
            _buildWalletCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildRefundCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _bookingIdController,
              decoration: const InputDecoration(labelText: 'Booking ID', hintText: 'Enter ID to refund'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _handleRefund(),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              child: const Text('Issue Refund'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _userIdController,
              decoration: const InputDecoration(labelText: 'User ID (Owner/Customer)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Note/Reason'),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: () => _handleWalletOp(true),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                  child: const Text('Manual Credit'),
                ),
                ElevatedButton(
                  onPressed: () => _handleWalletOp(false),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                  child: const Text('Manual Debit'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleRefund() async {
    if (_bookingIdController.text.isEmpty) return;
    final id = int.parse(_bookingIdController.text);
    final success = await context.read<BookingService>().refundPayment(id);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Refund processed successfully!')));
      _bookingIdController.clear();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Refund failed. Verify ID and Auth.')));
    }
  }

  Future<void> _handleWalletOp(bool isCredit) async {
    if (_userIdController.text.isEmpty || _amountController.text.isEmpty) return;
    final userId = int.parse(_userIdController.text);
    final amount = double.parse(_amountController.text);
    final note = _noteController.text;

    final service = context.read<WalletService>();
    final success = isCredit 
        ? await service.creditWallet(userId, amount, note)
        : await service.debitWallet(userId, amount, note);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${isCredit ? 'Credit' : 'Debit'} successful!')));
      _userIdController.clear();
      _amountController.clear();
      _noteController.clear();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Wallet operation failed.')));
    }
  }
}

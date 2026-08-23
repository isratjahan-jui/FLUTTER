import 'package:flutter/material.dart';
import '../../core/api/dio_client.dart';
import '../../core/api/api_endpoints.dart';
import '../../models/financial_models.dart';

class ReceiptLookupScreen extends StatefulWidget {
  const ReceiptLookupScreen({super.key});

  @override
  State<ReceiptLookupScreen> createState() => _ReceiptLookupScreenState();
}

class _ReceiptLookupScreenState extends State<ReceiptLookupScreen> {
  final _controller = TextEditingController();
  Receipt? _receipt;
  bool _isLoading = false;
  String? _error;

  Future<void> _handleSearch() async {
    if (_controller.text.isEmpty) return;
    setState(() {
      _isLoading = true;
      _error = null;
      _receipt = null;
    });

    try {
      final response = await DioClient().get('${ApiEndpoints.apiPrefix}/receipts/number/${_controller.text}');
      setState(() {
        _receipt = Receipt.fromJson(response.data);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Receipt not found';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receipt Lookup')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Receipt Number',
                suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _handleSearch),
              ),
            ),
            const SizedBox(height: 20),
            if (_isLoading) const CircularProgressIndicator(),
            if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
            if (_receipt != null) 
              Card(
                child: ListTile(
                  title: Text('Receipt #${_receipt!.receiptNumber}'),
                  subtitle: Text('Amount: BDT ${_receipt!.amount}\nDate: ${_receipt!.date}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

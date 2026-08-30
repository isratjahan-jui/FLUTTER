import 'package:flutter/material.dart';
import '../../config/DioConfig.dart';
import '../../config/ApiEndpoints.dart';
import '../../model/Receipt.dart';

class ReceiptLookupController extends StatefulWidget {
  const ReceiptLookupController({super.key});

  @override
  State<ReceiptLookupController> createState() => _ReceiptLookupControllerState();
}

class _ReceiptLookupControllerState extends State<ReceiptLookupController> {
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
      final response = await DioConfig().get('${ApiEndpoints.apiPrefix}/receipts/number/${_controller.text}');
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

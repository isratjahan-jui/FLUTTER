import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/invoice_provider.dart';
import 'package:intl/intl.dart';

class InvoiceViewerScreen extends StatefulWidget {
  final int bookingId;
  const InvoiceViewerScreen({super.key, required this.bookingId});

  @override
  State<InvoiceViewerScreen> createState() => _InvoiceViewerScreenState();
}

class _InvoiceViewerScreenState extends State<InvoiceViewerScreen> {
  @override
  void initState() {
    super.initState();
    // Assuming backend can fetch by bookingId or we filter from list
  }

  @override
  Widget build(BuildContext context) {
    final invoiceProvider = context.watch<InvoiceProvider>();
    // For simplicity, let's find the invoice from the list or fetch it
    // In a real app, you'd have GET /api/invoices/booking/{id}
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoice Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () {
              // trigger PDF download
              // invoiceProvider.downloadAndPrintPdf(invoiceId);
            },
          ),
        ],
      ),
      body: const Center(
        child: Text('Invoice Details Display (Mock)'),
      ),
    );
  }
}

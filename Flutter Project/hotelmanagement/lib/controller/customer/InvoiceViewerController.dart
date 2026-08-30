import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../model/Invoice.dart';
import '../../service/InvoiceService.dart';

class InvoiceViewerController extends StatefulWidget {
  final int bookingId;
  const InvoiceViewerController({super.key, required this.bookingId});

  @override
  State<InvoiceViewerController> createState() => _InvoiceViewerControllerState();
}

class _InvoiceViewerControllerState extends State<InvoiceViewerController> {
  List<Invoice>? _invoices;
  bool _isPrinting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // Backend endpoint exists: GET /api/invoices/booking/{bookingId}
    final invoices = await context.read<InvoiceService>().fetchBookingInvoices(widget.bookingId);
    if (!mounted) return;
    setState(() => _invoices = invoices);
  }

  Future<void> _print(Invoice invoice) async {
    setState(() => _isPrinting = true);
    await context.read<InvoiceService>().downloadAndPrintPdf(invoice.id);
    if (!mounted) return;
    setState(() => _isPrinting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invoice Details')),
      body: _invoices == null
          ? const Center(child: CircularProgressIndicator())
          : _invoices!.isEmpty
              ? const Center(child: Text('No invoice for this booking yet'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _invoices!.length,
                  itemBuilder: (context, index) {
                    final inv = _invoices![index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Icon(
                          inv.status == InvoiceStatus.PAID ? Icons.receipt : Icons.pending_actions,
                          color: inv.status == InvoiceStatus.PAID ? Colors.green : Colors.orange,
                        ),
                        title: Text('${inv.invoiceNumber} · BDT ${inv.amount}'),
                        subtitle: Text(
                          '${inv.type} · ${inv.status}\n'
                          'Booking #${inv.bookingId} · ${inv.date.toString().split(' ')[0]}',
                        ),
                        isThreeLine: true,
                        trailing: _isPrinting
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : IconButton(
                                icon: const Icon(Icons.print),
                                tooltip: 'Download & print PDF',
                                onPressed: () => _print(inv),
                              ),
                      ),
                    );
                  },
                ),
    );
  }
}

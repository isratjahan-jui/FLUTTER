import 'package:flutter/material.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/financial_models.dart';
import 'package:printing/printing.dart';
import 'dart:typed_data';

class InvoiceProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<Invoice> _invoices = [];
  bool _isLoading = false;
  String? _error;

  List<Invoice> get invoices => _invoices;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCustomerInvoices(int customerId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/invoices/customer/$customerId');
      _invoices = (response.data as List).map((e) => Invoice.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load invoices';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchOwnerInvoices(int ownerId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/invoices/owner/$ownerId');
      _invoices = (response.data as List).map((e) => Invoice.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load owner invoices';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> downloadAndPrintPdf(int invoiceId) async {
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/invoices/$invoiceId/pdf');
      // Assuming backend returns binary data for PDF
      final Uint8List pdfData = Uint8List.fromList(response.data);
      await Printing.layoutPdf(onLayout: (_) => pdfData);
    } catch (e) {
      debugPrint('Error printing PDF: $e');
    }
  }
}

import 'package:flutter/material.dart';
import '../config/DioConfig.dart';
import '../config/ApiEndpoints.dart';
import '../model/Wallet.dart';
import '../model/Transaction.dart';

class WalletService with ChangeNotifier {
  final DioConfig _dioClient = DioConfig();

  Wallet? _wallet;
  List<Transaction> _transactions = [];
  bool _isLoading = false;

  Wallet? get wallet => _wallet;
  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;

  Future<void> fetchUserWallet(int userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/wallets/user/$userId');
      _wallet = Wallet.fromJson(response.data);
      
      // Also fetch transactions
      if (_wallet != null) {
        final txResponse = await _dioClient.get('${ApiEndpoints.apiPrefix}/wallets/${_wallet!.id}/transactions');
        _transactions = (txResponse.data as List).map((e) => Transaction.fromJson(e)).toList();
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> creditWallet(int userId, double amount, String note) async {
    try {
      await _dioClient.post('${ApiEndpoints.apiPrefix}/wallets/credit', data: {
        'userId': userId,
        'amount': amount,
        'note': note,
      });
      await fetchUserWallet(userId);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> debitWallet(int userId, double amount, String note) async {
    try {
      await _dioClient.post('${ApiEndpoints.apiPrefix}/wallets/debit', data: {
        'userId': userId,
        'amount': amount,
        'note': note,
      });
      await fetchUserWallet(userId);
      return true;
    } catch (e) {
      return false;
    }
  }
}

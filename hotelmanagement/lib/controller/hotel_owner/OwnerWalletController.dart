import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/AuthService.dart';
import '../../service/WalletService.dart';
import 'package:intl/intl.dart';

class OwnerWalletController extends StatefulWidget {
  const OwnerWalletController({super.key});

  @override
  State<OwnerWalletController> createState() => _OwnerWalletControllerState();
}

class _OwnerWalletControllerState extends State<OwnerWalletController> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthService>().user?.id;
      if (userId != null) {
        context.read<WalletService>().fetchUserWallet(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final walletProvider = context.watch<WalletService>();
    final wallet = walletProvider.wallet;

    return Scaffold(
      appBar: AppBar(title: const Text('My Wallet')),
      body: walletProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(32),
                  width: double.infinity,
                  color: Colors.blue.shade800,
                  child: Column(
                    children: [
                      const Text('Current Balance', style: TextStyle(color: Colors.white70, fontSize: 16)),
                      const SizedBox(height: 8),
                      Text(
                        'BDT ${wallet?.balance ?? 0.0}',
                        style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Transaction History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: ListView.separated(
                    itemCount: walletProvider.transactions.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final tx = walletProvider.transactions[index];
                      final isCredit = tx.type.name == 'CREDIT';
                      return ListTile(
                        leading: Icon(
                          isCredit ? Icons.add_circle : Icons.remove_circle,
                          color: isCredit ? Colors.green : Colors.red,
                        ),
                        title: Text(tx.note ?? 'Transaction #${tx.id}'),
                        subtitle: Text(DateFormat('MMM dd, yyyy').format(tx.date)),
                        trailing: Text(
                          '${isCredit ? "+" : "-"} BDT ${tx.amount}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isCredit ? Colors.green : Colors.red,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

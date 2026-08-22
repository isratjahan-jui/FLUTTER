import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/deals_provider.dart';
import '../../models/deal_model.dart';

class ManageDealsScreen extends StatefulWidget {
  final int hotelId;
  const ManageDealsScreen({super.key, required this.hotelId});

  @override
  State<ManageDealsScreen> createState() => _ManageDealsScreenState();
}

class _ManageDealsScreenState extends State<ManageDealsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DealsProvider>().fetchHotelDeals(widget.hotelId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dealsProvider = context.watch<DealsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Deals')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add deal dialog
        },
        child: const Icon(Icons.add),
      ),
      body: dealsProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: dealsProvider.deals.length,
              itemBuilder: (context, index) {
                final deal = dealsProvider.deals[index];
                return ListTile(
                  title: Text(deal.title),
                  subtitle: Text('${deal.type.name}: ${deal.value}'),
                  trailing: Text('Expires: ${deal.endDate.toString().split(' ')[0]}'),
                );
              },
            ),
    );
  }
}

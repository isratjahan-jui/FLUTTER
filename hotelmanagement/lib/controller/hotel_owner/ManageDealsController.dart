import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../model/Deal.dart';
import '../../service/DealsService.dart';

class ManageDealsController extends StatefulWidget {
  final int hotelId;
  const ManageDealsController({super.key, required this.hotelId});

  @override
  State<ManageDealsController> createState() => _ManageDealsControllerState();
}

class _ManageDealsControllerState extends State<ManageDealsController> {
  List<Deal> _deals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final deals = await context.read<DealsService>().fetchHotelDeals(widget.hotelId);
    if (!mounted) return;
    setState(() {
      _deals = deals;
      _isLoading = false;
    });
  }

  Future<void> _openDealDialog({Deal? existing}) async {
    final isEdit = existing != null;
    DealType selectedType = existing?.type ?? DealType.PERCENTAGE;
    double? percent = existing?.discountPercent;
    double? amount = existing?.discountAmount;

    final titleController = TextEditingController(text: existing?.title ?? '');
    final descriptionController = TextEditingController(text: existing?.description ?? '');
    final valueController = TextEditingController(
      text: existing != null ? existing.value.toString() : '',
    );
    DateTime startDate = existing?.startDate ?? DateTime.now();
    DateTime endDate = existing?.endDate ?? DateTime.now().add(const Duration(days: 30));

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'Edit Deal' : 'Add Deal'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
                TextField(controller: descriptionController, decoration: const InputDecoration(labelText: 'Description (optional)')),
                DropdownButtonFormField<DealType>(
                  initialValue: selectedType,
                  items: DealType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(),
                  onChanged: (v) => setDialogState(() => selectedType = v!),
                  decoration: const InputDecoration(labelText: 'Type'),
                ),
                TextField(
                  controller: valueController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: selectedType == DealType.PERCENTAGE ? 'Discount %' : 'Discount Amount (BDT)',
                  ),
                  onChanged: (v) {
                    final parsed = double.tryParse(v);
                    setDialogState(() {
                      if (selectedType == DealType.PERCENTAGE) {
                        percent = parsed;
                        amount = null;
                      } else {
                        amount = parsed;
                        percent = null;
                      }
                    });
                  },
                ),
                Row(
                  children: [
                    Expanded(child: Text('Start: ${startDate.toString().split(' ')[0]}')),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: startDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) setDialogState(() => startDate = picked);
                      },
                      child: const Text('Change'),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: Text('End: ${endDate.toString().split(' ')[0]}')),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: endDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) setDialogState(() => endDate = picked);
                      },
                      child: const Text('Change'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty || valueController.text.trim().isEmpty) return;
                Navigator.pop(dialogContext, true);
              },
              child: Text(isEdit ? 'Update' : 'Create'),
            ),
          ],
        ),
      ),
    );

    if (saved != true || !mounted) return;

    final deal = Deal(
      id: existing?.id ?? 0,
      title: titleController.text.trim(),
      description: descriptionController.text.trim().isEmpty ? null : descriptionController.text.trim(),
      type: selectedType,
      value: selectedType == DealType.PERCENTAGE ? (percent ?? 0) : (amount ?? 0),
      startDate: startDate,
      endDate: endDate,
      hotelId: widget.hotelId,
      roomId: existing?.roomId,
      isActive: existing?.isActive ?? true,
    );

    final provider = context.read<DealsService>();
    final success = isEdit ? await provider.updateDeal(existing.id, deal) : await provider.createDeal(deal);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'Deal ${isEdit ? 'updated' : 'created'}' : 'Failed to save deal')),
    );
    await _reload();
  }

  Future<void> _deleteDeal(Deal deal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Deal'),
        content: Text('Delete "${deal.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final success = await context.read<DealsService>().deleteDeal(deal.id, widget.hotelId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? 'Deal deleted' : 'Failed to delete')));
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Deals')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openDealDialog(),
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _deals.isEmpty
              ? const Center(child: Text('No deals yet. Tap + to add one.'))
              : ListView.builder(
                  itemCount: _deals.length,
                  itemBuilder: (context, index) {
                    final deal = _deals[index];
                    return ListTile(
                      title: Text(deal.title),
                      subtitle: Text('${deal.type.name}: ${deal.value}${deal.type == DealType.PERCENTAGE ? '%' : ' BDT'}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Till ${deal.endDate.toString().split(' ')[0]}'),
                          IconButton(icon: const Icon(Icons.edit), onPressed: () => _openDealDialog(existing: deal)),
                          IconButton(icon: const Icon(Icons.delete), onPressed: () => _deleteDeal(deal)),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}

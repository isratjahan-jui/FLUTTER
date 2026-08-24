import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/coupon_model.dart';
import '../../providers/coupon_provider.dart';

class ManageCouponsScreen extends StatefulWidget {
  final int hotelId;
  const ManageCouponsScreen({super.key, required this.hotelId});

  @override
  State<ManageCouponsScreen> createState() => _ManageCouponsScreenState();
}

class _ManageCouponsScreenState extends State<ManageCouponsScreen> {
  List<Coupon> _coupons = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final coupons = await context.read<CouponProvider>().fetchHotelCoupons(widget.hotelId);
    if (!mounted) return;
    setState(() {
      _coupons = coupons;
      _isLoading = false;
    });
  }

  Future<void> _openCouponDialog({Coupon? existing}) async {
    final isEdit = existing != null;
    bool isPercentage = existing?.isPercentage ?? true;

    final codeController = TextEditingController(text: existing?.code ?? '');
    final valueController = TextEditingController(
      text: existing != null ? existing.displayValue.toString() : '',
    );
    final usageLimitController = TextEditingController(text: existing?.usageLimit?.toString() ?? '');
    DateTime validFrom = existing?.validFrom ?? DateTime.now();
    DateTime validUntil = existing?.validUntil ?? DateTime.now().add(const Duration(days: 30));

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'Edit Coupon' : 'Add Coupon'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: codeController,
                  enabled: !isEdit,
                  decoration: const InputDecoration(labelText: 'Code'),
                ),
                SwitchListTile(
                  title: Text(isPercentage ? 'Percentage off' : 'Flat amount off (BDT)'),
                  value: isPercentage,
                  onChanged: (v) => setDialogState(() => isPercentage = v),
                ),
                TextField(
                  controller: valueController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: isPercentage ? 'Discount %' : 'Discount Amount (BDT)',
                  ),
                ),
                TextField(
                  controller: usageLimitController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Usage limit (optional)'),
                ),
                Row(
                  children: [
                    Expanded(child: Text('From: ${validFrom.toString().split(' ')[0]}')),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: validFrom,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) setDialogState(() => validFrom = picked);
                      },
                      child: const Text('Change'),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: Text('Until: ${validUntil.toString().split(' ')[0]}')),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: validUntil,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) setDialogState(() => validUntil = picked);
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
                if (codeController.text.trim().isEmpty || valueController.text.trim().isEmpty) return;
                Navigator.pop(dialogContext, true);
              },
              child: Text(isEdit ? 'Update' : 'Create'),
            ),
          ],
        ),
      ),
    );

    if (saved != true || !mounted) return;

    final parsedValue = double.tryParse(valueController.text.trim());
    if (parsedValue == null) return;

    final coupon = Coupon(
      id: existing?.id ?? 0,
      code: codeController.text.trim(),
      discountPercent: isPercentage ? parsedValue : null,
      discountAmount: isPercentage ? null : parsedValue,
      validFrom: validFrom,
      validUntil: validUntil,
      usageLimit: int.tryParse(usageLimitController.text.trim()),
      hotelId: widget.hotelId,
      isActive: existing?.isActive ?? true,
    );

    final provider = context.read<CouponProvider>();
    final success = isEdit ? await provider.updateCoupon(existing.id, coupon) : await provider.createCoupon(coupon);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'Coupon ${isEdit ? 'updated' : 'created'}' : 'Failed to save coupon')),
    );
    await _reload();
  }

  Future<void> _toggleActive(Coupon coupon, bool active) async {
    final provider = context.read<CouponProvider>();
    final success = active
        ? await provider.activateCoupon(coupon.id, widget.hotelId)
        : await provider.deactivateCoupon(coupon.id, widget.hotelId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? (active ? 'Coupon activated' : 'Coupon deactivated') : 'Failed')),
    );
    await _reload();
  }

  Future<void> _deleteCoupon(Coupon coupon) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Coupon'),
        content: Text('Delete "${coupon.code}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final success = await context.read<CouponProvider>().deleteCoupon(coupon.id, widget.hotelId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? 'Coupon deleted' : 'Failed to delete')));
    await _reload();
  }

  Future<void> _redeemCoupon(Coupon coupon) async {
    final success = await context.read<CouponProvider>().redeemCoupon(coupon.code, widget.hotelId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'Redeemed "${coupon.code}" (walk-in)' : 'Redeem failed')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Coupons')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openCouponDialog(),
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _coupons.isEmpty
              ? const Center(child: Text('No coupons yet. Tap + to add one.'))
              : ListView.builder(
                  itemCount: _coupons.length,
                  itemBuilder: (context, index) {
                    final coupon = _coupons[index];
                    final subtitle = StringBuffer(
                      '${coupon.isPercentage ? '${coupon.discountPercent}%' : 'BDT ${coupon.discountAmount}'}',
                    );
                    if (coupon.validUntil != null) subtitle.write(' · till ${coupon.validUntil.toString().split(' ')[0]}');
                    if (coupon.usageLimit != null) subtitle.write(' · used ${coupon.usedCount ?? 0}/${coupon.usageLimit}');
                    return ListTile(
                      title: Text(coupon.code),
                      subtitle: Text(subtitle.toString()),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(value: coupon.isActive, onChanged: (v) => _toggleActive(coupon, v)),
                          PopupMenuButton<String>(
                            onSelected: (action) {
                              if (action == 'edit') _openCouponDialog(existing: coupon);
                              if (action == 'delete') _deleteCoupon(coupon);
                              if (action == 'redeem') _redeemCoupon(coupon);
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(value: 'redeem', child: Text('Mark redeemed (walk-in)')),
                              PopupMenuItem(value: 'delete', child: Text('Delete')),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/coupon_provider.dart';
import '../../models/coupon_model.dart';
import '../../core/api/dio_client.dart';
import '../../core/api/api_endpoints.dart';

class ManageCouponsScreen extends StatefulWidget {
  final int hotelId;
  const ManageCouponsScreen({super.key, required this.hotelId});

  @override
  State<ManageCouponsScreen> createState() => _ManageCouponsScreenState();
}

class _ManageCouponsScreenState extends State<ManageCouponsScreen> {
  List<Coupon> _coupons = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchCoupons();
  }

  Future<void> _fetchCoupons() async {
    setState(() => _isLoading = true);
    try {
      final response = await DioClient().get('${ApiEndpoints.apiPrefix}/coupons/hotel/${widget.hotelId}');
      setState(() {
        _coupons = (response.data as List).map((e) => Coupon.fromJson(e)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Coupons')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add coupon dialog
        },
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _coupons.length,
              itemBuilder: (context, index) {
                final coupon = _coupons[index];
                return ListTile(
                  title: Text(coupon.code),
                  subtitle: Text('${coupon.discountType}: ${coupon.discountValue}'),
                  trailing: Switch(
                    value: coupon.isActive,
                    onChanged: (val) {
                      // Toggle active status
                    },
                  ),
                );
              },
            ),
    );
  }
}

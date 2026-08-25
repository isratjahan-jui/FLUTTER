import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/AdminService.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class ReviewModerationController extends StatefulWidget {
  const ReviewModerationController({super.key});

  @override
  State<ReviewModerationController> createState() => _ReviewModerationControllerState();
}

class _ReviewModerationControllerState extends State<ReviewModerationController> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminService>().fetchPendingReviews();
    });
  }

  @override
  Widget build(BuildContext context) {
    final adminService = context.watch<AdminService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Review Moderation')),
      body: adminService.isLoading
          ? const Center(child: CircularProgressIndicator())
          : adminService.pendingReviews.isEmpty
              ? const Center(child: Text('No pending reviews.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: adminService.pendingReviews.length,
                  itemBuilder: (context, index) {
                    final review = adminService.pendingReviews[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(review.customerName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                RatingBarIndicator(
                                  rating: review.rating.toDouble(),
                                  itemBuilder: (context, index) => const Icon(Icons.star, color: Colors.amber),
                                  itemCount: 5,
                                  itemSize: 18.0,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('For: ${review.hotelName}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            const SizedBox(height: 8),
                            Text(review.comment),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () => adminService.moderateReview(review.id, false),
                                  child: const Text('Reject', style: TextStyle(color: Colors.red)),
                                ),
                                ElevatedButton(
                                  onPressed: () => adminService.moderateReview(review.id, true),
                                  child: const Text('Approve'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

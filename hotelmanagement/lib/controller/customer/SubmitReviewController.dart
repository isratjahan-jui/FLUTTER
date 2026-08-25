import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:provider/provider.dart';
import '../../service/AuthService.dart';
import '../../service/ReviewService.dart';

class SubmitReviewController extends StatefulWidget {
  final int hotelId;
  final String hotelName;

  const SubmitReviewController({super.key, required this.hotelId, required this.hotelName});

  @override
  State<SubmitReviewController> createState() => _SubmitReviewControllerState();
}

class _SubmitReviewControllerState extends State<SubmitReviewController> {
  double _rating = 5;
  final _commentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Review ${widget.hotelName}')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text('How was your stay?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            RatingBar.builder(
              initialRating: 5,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: false,
              itemCount: 5,
              itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
              itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
              onRatingUpdate: (rating) => setState(() => _rating = rating),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _commentController,
              decoration: const InputDecoration(labelText: 'Write your comment...', border: OutlineInputBorder()),
              maxLines: 4,
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () async {
                final auth = context.read<AuthService>();
                final success = await context.read<ReviewService>().submitReview(
                  hotelId: widget.hotelId,
                  customerId: auth.user!.id,
                  rating: _rating.toInt(),
                  comment: _commentController.text,
                );
                if (!context.mounted) return;
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Review submitted for moderation!')));
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: const Text('Submit Review'),
            ),
          ],
        ),
      ),
    );
  }
}

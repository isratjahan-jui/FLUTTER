import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:go_router/go_router.dart';

class PaymentGatewayController extends StatefulWidget {
  final String url;
  const PaymentGatewayController({super.key, required this.url});

  @override
  State<PaymentGatewayController> createState() => _PaymentGatewayControllerState();
}

class _PaymentGatewayControllerState extends State<PaymentGatewayController> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            // Check for success/fail/cancel URLs from backend
            if (url.contains('/api/payments/sslcommerz/success')) {
              context.go('/customer'); // Redirect to home or bookings
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment Successful!')));
            } else if (url.contains('/api/payments/sslcommerz/fail') || url.contains('/api/payments/sslcommerz/cancel')) {
              context.pop();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment Failed or Cancelled')));
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Secure Payment')),
      body: WebViewWidget(controller: _controller),
    );
  }
}

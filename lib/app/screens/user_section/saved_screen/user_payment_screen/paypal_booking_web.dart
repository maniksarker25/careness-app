import 'package:carenes/app/controller/user_controller/user_shop_booking_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:get/get.dart';

class PaypalBookingWeb extends StatefulWidget {
  final String url;
  final String? title;

  const PaypalBookingWeb({super.key, required this.url, this.title});

  @override
  State<PaypalBookingWeb> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<PaypalBookingWeb> {
  late final WebViewController _controller;
  var loadingPercentage = 0;
  bool _isLoading = true;

  final UserShopBookingController controller =
      Get.find<UserShopBookingController>();
  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() {
              _isLoading = true;
              loadingPercentage = 0;
            });
          },
          onProgress: (progress) {
            setState(() {
              loadingPercentage = progress;
            });
          },
          onPageFinished: (url) {
            setState(() {
              _isLoading = false;
              loadingPercentage = 100;
            });
          },
          onHttpError: (error) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (error) {
            setState(() {
              _isLoading = false;
            });
          },
          onNavigationRequest: (request) {
            Uri uri = Uri.parse(request.url);
            if (uri.host.contains("localhost") &&
                uri.path.contains("payment-succes")) {
              String? token = uri.queryParameters["token"];
              if (token != null) {
                controller.paypalOrder(orderId: token);
              }
              Future.delayed(const Duration(milliseconds: 500), () {
                if (mounted) {
                  _showRedirectDialog();
                }
              });
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  void _showRedirectDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Success'),
          content: const Text('Payment successfully completed.'),
          actions: [
            TextButton(
              onPressed: () {
                Get.offAllNamed(AppRoute.homeScreen);
              },
              child: const Text(
                'Go to Home',
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.white,
        centerTitle: true,
        title: Text(
          widget.title ?? 'Paypal',
          style: const TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(
            controller: _controller,
          ),
          if (_isLoading)
            LinearProgressIndicator(
              value: loadingPercentage / 100.0,
              backgroundColor: Colors.grey[200],
              minHeight: 3,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
            ),
        ],
      ),
    );
  }
}

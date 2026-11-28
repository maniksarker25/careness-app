import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

// webview screen for owner fee payment via stripe
class OwnerWebViewScreen extends StatefulWidget {
  final String url;
  final String? title;

  const OwnerWebViewScreen({
    super.key,
    required this.url,
    this.title,
  });

  @override
  State<OwnerWebViewScreen> createState() => _OwnerWebViewScreenState();
}

class _OwnerWebViewScreenState extends State<OwnerWebViewScreen> {
  late final WebViewController _controller;
  int _loadingPercentage = 0;
  bool _isLoading = true;

  // guards against firing completion or cancel handlers multiple times
  bool _isHandled = false;

  @override
  void initState() {
    super.initState();
    // initialize controller with navigation monitoring to allow stripe checkout flow
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() {
              _isLoading = true;
              _loadingPercentage = 0;
            });
            _evaluateUrl(url);
          },
          onProgress: (progress) {
            setState(() {
              _loadingPercentage = progress;
            });
          },
          onPageFinished: (url) {
            setState(() {
              _isLoading = false;
              _loadingPercentage = 100;
            });
            _evaluateUrl(url);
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
            final url = request.url;
            if (_isCancelUrl(url)) {
              _handleCancellation();
              return NavigationDecision.prevent;
            }
            if (_isSuccessUrl(url)) {
              _showRedirectDialog();
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  // evaluate url to check for success or cancel during lifecycle events
  void _evaluateUrl(String url) {
    if (_isHandled) return;

    if (_isCancelUrl(url)) {
      _handleCancellation();
    } else if (_isSuccessUrl(url)) {
      _showRedirectDialog();
    }
  }

  // inspect url to determine if owner cancelled fee payment
  bool _isCancelUrl(String urlString) {
    if (urlString.isEmpty) return false;
    final lower = urlString.toLowerCase();
    return lower.contains("cancel=true") ||
        lower.contains("/cancel") ||
        lower.contains("payment-cancel") ||
        lower.contains("status=cancelled") ||
        lower.contains("status=canceled") ||
        lower.contains("failure=true");
  }

  // inspect url to determine if payment has succeeded and returned to app host
  bool _isSuccessUrl(String urlString) {
    if (urlString.isEmpty) return false;

    // strip fragments to avoid matching initial checkout url
    final cleanCurrent = urlString.split('#').first;
    final cleanInitial = widget.url.split('#').first;
    if (cleanCurrent == cleanInitial) return false;

    final uri = Uri.tryParse(urlString);
    if (uri == null) return false;

    final lower = urlString.toLowerCase();

    if (_isCancelUrl(urlString)) return false;

    // explicit success indicators
    if (lower.contains("payment-success") ||
        lower.contains("admin-fee-success") ||
        lower.contains("stripe-success") ||
        lower.contains("success=true") ||
        lower.contains("status=succeeded") ||
        lower.contains("status=success")) {
      return true;
    }

    if (uri.host.contains("stripe.com") || uri.host.contains("link.com")) {
      return uri.path.endsWith("/success") || uri.path.contains("/success");
    }

    if (uri.queryParameters.containsKey("session_id")) {
      return true;
    }

    final isCarenesHost = uri.host.contains("carenes.de") ||
        uri.host.contains("localhost") ||
        uri.host.contains("devtunnels.ms");

    if (isCarenesHost) {
      return true;
    }

    return false;
  }

  // handle cancellation and return to payment screen
  void _handleCancellation() {
    if (_isHandled) return;
    _isHandled = true;

    toastMessage(message: "Payment cancelled".tr);
    Get.back();
  }

  // present completion dialog to inform owner of successful admin fee payment
  void _showRedirectDialog() {
    if (_isHandled) return;
    _isHandled = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text('Success'.tr),
          content: Text(
            'Your Payment is Complete. Click below to return to the home page.'.tr,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Get.offAllNamed(AppRoute.ownerAccountScreen);
              },
              child: Text(
                'Go to Home'.tr,
                style: const TextStyle(color: Colors.blue),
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
          widget.title ?? 'Stripe',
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
              value: _loadingPercentage / 100.0,
              backgroundColor: Colors.grey[200],
              minHeight: 3,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
            ),
        ],
      ),
    );
  }
}

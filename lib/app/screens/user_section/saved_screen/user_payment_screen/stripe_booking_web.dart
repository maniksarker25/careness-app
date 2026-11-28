import 'package:carenes/app/controller/user_controller/user_shop_booking_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

// webview screen dedicated to loading and monitoring stripe online checkout sessions
class StripeBookingWeb extends StatefulWidget {
  final String url;
  final String? title;

  const StripeBookingWeb({
    super.key,
    required this.url,
    this.title,
  });

  @override
  State<StripeBookingWeb> createState() => _StripeBookingWebState();
}

class _StripeBookingWebState extends State<StripeBookingWeb> {
  late final WebViewController _controller;
  int _loadingPercentage = 0;
  bool _isLoading = true;

  // guards against executing the completion or cancellation callback multiple times
  bool _isHandled = false;

  @override
  void initState() {
    super.initState();
    // initialize webview controller to allow navigation through stripe payment gateway
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() {
              _isLoading = true;
              _loadingPercentage = 0;
            });
            // catch redirects that occur via direct 302 responses without onNavigationRequest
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
            // ensure terminal redirection state is caught once the page finishes loading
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
              _handleSuccess();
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
      _handleSuccess();
    }
  }

  // inspect url to determine if user cancelled checkout or payment failed
  bool _isCancelUrl(String urlString) {
    if (urlString.isEmpty) return false;
    final lower = urlString.toLowerCase();
    return lower.contains("cancel=true") ||
        lower.contains("/cancel") ||
        lower.contains("payment-cancel") ||
        lower.contains("booking-cancel") ||
        lower.contains("status=cancelled") ||
        lower.contains("status=canceled") ||
        lower.contains("payment-failed") ||
        lower.contains("booking-failed") ||
        lower.contains("failure=true");
  }

  // inspect url to determine if stripe completed payment and redirected to return host
  bool _isSuccessUrl(String urlString) {
    if (urlString.isEmpty) return false;

    // strip fragments to avoid matching initial checkout url
    final cleanCurrent = urlString.split('#').first;
    final cleanInitial = widget.url.split('#').first;
    if (cleanCurrent == cleanInitial) return false;

    final uri = Uri.tryParse(urlString);
    if (uri == null) return false;

    final lower = urlString.toLowerCase();

    // cancel takes absolute precedence over success indicators
    if (_isCancelUrl(urlString)) return false;

    // explicit success endpoints or params configured in backend or stripe callbacks
    if (lower.contains("payment-success") ||
        lower.contains("booking-success") ||
        lower.contains("payment-succes") ||
        lower.contains("stripe-success") ||
        lower.contains("admin-fee-success") ||
        lower.contains("success=true") ||
        lower.contains("status=succeeded") ||
        lower.contains("status=success") ||
        lower.contains("redirect_status=succeeded")) {
      return true;
    }

    // stripe-hosted checkout success screen
    if (uri.host.contains("stripe.com") || uri.host.contains("link.com")) {
      return uri.path.endsWith("/success") || uri.path.contains("/success");
    }

    // stripe checkout session success query param
    if (uri.queryParameters.containsKey("session_id")) {
      return true;
    }

    // redirected back to carenes backend/frontend domain after leaving stripe checkout
    final isCarenesHost = uri.host.contains("carenes.de") ||
        uri.host.contains("localhost") ||
        uri.host.contains("devtunnels.ms");

    if (isCarenesHost) {
      return true;
    }

    return false;
  }

  // handle cancellation and return to payment selection screen
  void _handleCancellation() {
    if (_isHandled) return;
    _isHandled = true;

    toastMessage(message: "Payment cancelled".tr);
    Get.back();
  }

  // handle successful stripe transaction and present booking confirmation dialog
  void _handleSuccess() {
    if (_isHandled) return;
    _isHandled = true;

    if (Get.isRegistered<UserShopBookingController>()) {
      final controller = Get.find<UserShopBookingController>();
      controller.onOnlinePaymentSuccess();
    } else {
      _showFallbackSuccessDialog();
    }
  }

  // fallback dialog in the rare event the booking controller was discarded
  void _showFallbackSuccessDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                  size: 44,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Booking Confirmed!".tr,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Your appointment has been successfully booked.".tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () {
                  Get.offAllNamed(AppRoute.homeScreen);
                },
                child: Text(
                  "Back to Home".tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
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

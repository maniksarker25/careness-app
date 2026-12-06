import 'dart:convert';

import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Salon setting: show completed pay-at-salon bookings in the transaction log
/// (off by default, stored on the server via /client/settings).
class PayOnShopLogSetting extends StatefulWidget {
  const PayOnShopLogSetting({super.key});

  @override
  State<PayOnShopLogSetting> createState() => _PayOnShopLogSettingState();
}

class _PayOnShopLogSettingState extends State<PayOnShopLogSetting> {
  static const _key = 'showPayOnShopInTransactions';
  bool? _enabled;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final response = await ApiClient.getData(ApiUrl.shopSettings);
    if (!mounted) return;
    if (response.statusCode == 200 && response.body is Map) {
      setState(() => _enabled = response.body['data']?[_key] == true);
    } else {
      setState(() => _enabled = false);
    }
  }

  Future<void> _toggle(bool value) async {
    if (_saving || _enabled == null) return;
    final previous = _enabled!;
    setState(() {
      _enabled = value;
      _saving = true;
    });
    final response = await ApiClient.patchData(
      ApiUrl.shopSettings,
      jsonEncode({_key: value}),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (response.statusCode == 200) {
      toastMessage(message: "Setting saved".tr);
    } else {
      setState(() => _enabled = previous);
      ApiChecker.checkApi(response);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _enabled;
    return InkWell(
      onTap: enabled == null ? null : () => _toggle(!enabled),
      borderRadius: BorderRadius.circular(16),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.storefront_outlined,
                color: AppColors.primaryColor, size: 20),
            const SizedBox(width: 16),
            Expanded(
              child: CustomText(
                textAlign: TextAlign.start,
                text: "Show pay-at-salon bookings in the transaction log".tr,
                fontSize: 15,
                fontWeight: FontWeight.w400,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                color: AppColors.black,
              ),
            ),
            const SizedBox(width: 12),
            enabled == null
                ? const SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                : Switch.adaptive(
                    value: enabled,
                    activeTrackColor: AppColors.primaryColor,
                    onChanged: _saving ? null : _toggle,
                  ),
          ],
        ),
      ),
    );
  }
}

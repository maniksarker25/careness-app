import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// New Google / Apple account from the sign-in screen: customer or salon?
/// Also collects the terms + privacy consent the e-mail sign-up asks for.
/// Returns 'customer' / 'client', or null when dismissed.
Future<String?> showSocialRoleDialog() {
  String? role;
  bool agreed = false;
  return Get.dialog<String>(
    StatefulBuilder(builder: (context, setState) {
      Widget option(String value, IconData icon, String label) {
        final selected = role == value;
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => role = value),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? AppColors.primaryColor : Colors.grey.shade300,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(children: [
              Icon(icon, color: AppColors.primaryColor),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
              if (selected) const Icon(Icons.check_circle, color: AppColors.primaryColor),
            ]),
          ),
        );
      }

      return AlertDialog(
        title: Text('Create a new account'.tr),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('social_role_question'.tr),
            const SizedBox(height: 14),
            option('customer', Icons.person_outline, 'I want to book appointments'.tr),
            option('client', Icons.storefront_outlined, 'I own a salon'.tr),
            const SizedBox(height: 4),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Checkbox(
                value: agreed,
                activeColor: AppColors.primaryColor,
                onChanged: (v) => setState(() => agreed = v ?? false),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text.rich(TextSpan(
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                    children: [
                      TextSpan(text: '${'I agree to the'.tr} '),
                      TextSpan(
                        text: 'terms and conditions'.tr,
                        style: const TextStyle(color: AppColors.primaryColor, decoration: TextDecoration.underline),
                        recognizer: TapGestureRecognizer()..onTap = () => Get.toNamed(AppRoute.termsScreen),
                      ),
                      TextSpan(text: ' ${'and'.tr} '),
                      TextSpan(
                        text: AppStrings.privacyPolicy.tr,
                        style: const TextStyle(color: AppColors.primaryColor, decoration: TextDecoration.underline),
                        recognizer: TapGestureRecognizer()..onTap = () => Get.toNamed(AppRoute.privacyScreen),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  )),
                ),
              ),
            ]),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Cancel'.tr)),
          TextButton(
            onPressed: role != null && agreed ? () => Get.back(result: role) : null,
            child: Text('Continue'.tr),
          ),
        ],
      );
    }),
  );
}

/// Apple shares the name only once (and the user may hide it): ask for it.
/// Returns [firstName, lastName], or null when dismissed.
Future<List<String>?> showSocialNameDialog({String? firstName, String? lastName}) {
  final first = TextEditingController(text: firstName ?? '');
  final last = TextEditingController(text: lastName ?? '');
  final formKey = GlobalKey<FormState>();
  String? required(String? v) => (v == null || v.trim().isEmpty) ? 'This field is required'.tr : null;
  return Get.dialog<List<String>>(
    AlertDialog(
      title: Text('Your name'.tr),
      content: Form(
        key: formKey,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('social_name_hint'.tr),
          const SizedBox(height: 12),
          TextFormField(
            controller: first,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: AppStrings.firstName.tr),
            validator: required,
          ),
          TextFormField(
            controller: last,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: AppStrings.lastName.tr),
            validator: required,
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: Text('Cancel'.tr)),
        TextButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Get.back(result: [first.text.trim(), last.text.trim()]);
            }
          },
          child: Text('Continue'.tr),
        ),
      ],
    ),
    barrierDismissible: false,
  );
}

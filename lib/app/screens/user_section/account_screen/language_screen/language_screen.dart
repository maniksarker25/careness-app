import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:carenes/app/global/controllers/language_controller/language_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';

class LanguageScreen extends StatelessWidget {
  LanguageScreen({super.key});

  final LanguageController languageController = Get.find<LanguageController>();
  final List<String> languageList = ["English", "German"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.language.tr,
        iconData: Icons.arrow_back,
      ),
      body: Obx(() {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: AppStrings.selectYourLanguage.tr,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
              const SizedBox(height: 20),
              _buildLanguageCard(
                languageName: "English".tr,
                isSelected: languageController.selectedCategory.value == 0,
                onTap: () => _changeLanguage(0),
              ),
              const SizedBox(height: 12),
              _buildLanguageCard(
                languageName: "German".tr,
                isSelected: languageController.selectedCategory.value == 1,
                onTap: () => _changeLanguage(1),
              ),
            ],
          ),
        );
      }),
      );
  }

  Widget _buildLanguageCard({
    required String languageName,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryColor : Colors.grey[200]!,
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.primaryColor.withOpacity(0.04)
                  : Colors.black.withOpacity(0.01),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CustomText(
              text: languageName,
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? AppColors.primaryColor : AppColors.black,
            ),
            const Spacer(),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primaryColor,
                size: 22,
              )
            else
              Icon(
                Icons.circle_outlined,
                color: Colors.grey[300]!,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }

  void _changeLanguage(int index) {
    SharePrefsHelper.setBool(
        AppConstants.isEnglishLanguageSelected, index == 0);

    final selectedLocale =
        index == 0 ? const Locale("en", "US") : const Locale("de", "DE");
    Get.updateLocale(selectedLocale);

    languageController.selectedCategory.value = index;
    languageController.language.text = languageList[index];
    languageController.isLanguage.value = false;
  }
}

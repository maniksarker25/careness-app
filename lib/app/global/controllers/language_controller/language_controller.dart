import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/utils/app_constants.dart';

class LanguageController extends GetxController {
  RxBool isLanguage = false.obs;
  RxInt selectedCategory = 0.obs;
  TextEditingController language = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadSavedLanguage();
  }

  Future<void> loadSavedLanguage() async {
    bool isEnglishSelected = (await SharePrefsHelper.getBool(
          AppConstants.isEnglishLanguageSelected,
        ) ??
        true);

    selectedCategory.value = isEnglishSelected ? 0 : 1;
    language.text = isEnglishSelected ? "English" : "German";
  }
}

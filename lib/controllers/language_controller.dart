import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/material.dart';
import 'package:jothidam/utilities/AppConstants.dart';
import 'package:jothidam/utilities/debug.dart';

class LocalizationController extends GetxController {
  final GetStorage _box = GetStorage();

  // Store the current locale, default to 'en'
  Locale currentLocale = const Locale('en');

  @override
  void onInit() {
    // Load saved language or default to 'en'
    String savedLanguage = _box.read(LocalConstants.Language_Code) ?? 'en';
    currentLocale = Locale(savedLanguage);
    super.onInit();
  }

  // Change the language dynamically
  void changeLanguage(String languageCode) {
    // Save the new language code in GetStorage
    _box.write(LocalConstants.Language_Code, languageCode);
    debug(languageCode);
    // Update the app's locale
    Get.updateLocale(Locale(languageCode));
  }
}

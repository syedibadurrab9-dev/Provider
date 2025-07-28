import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jothidam/utilities/AppConstants.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:jothidam/utilities/debug.dart';

import '../data/model/user_model.dart';
import '../data/respository/account_setup_repo.dart';
import '../utilities/customWidgets/customSnackbar.dart';
import 'auth_controller.dart';
import 'language_controller.dart';

class DashboardController extends GetxController with GetTickerProviderStateMixin {
  late AnimationController animationController;
  late double drawerMaxWidth;
  UserModel userModel = UserModel();
  var isEnglishSelected = true.obs;
  LocalizationController loCont = Get.find();
  List<double> earnings = [500, 750, 900, 600, 450, 800, 1000];
  String selectedPeriod = 'Last 7 days';
  int? selectedBarIndex;
  double maxEarning = 100;
  double minEarning = 0;
  double? averageEarning;
  List<double> percentages = [1.2, 1.5, 1.0, 2.3, 2.7, 3.0, 2.5];
  // Function to change the language
  var isLoading = false.obs;
  final AuthController _authController = Get.find();
  final AccountSetupRepo accountSetupRepo = Get.find();
  var slide = 0.0.obs; // Use RxDouble for slide
  var scale = 1.0.obs; // Use RxDouble for scale
  @override
  void onInit() {
    // TODO: implement onInit
    debug('we are here');
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    animationController.addListener(() {
      slide.value = drawerMaxWidth * animationController.value;
      scale.value = 1 - (animationController.value * 0.2);
    });
    super.onInit();
  }

  void initializeData() {
    updateStatistics();
    getData();
  }

  void changeLanguage(String langCode) {
    loCont.changeLanguage(langCode);
    isEnglishSelected.value = (langCode == 'en');
  }

  Future<void> getData() async {
    await _authController.getDataUser();
    userModel = await accountSetupRepo.readUserData();
    update(['userData']); // Update the specific part that listens to user data
    update(['userInfo']); // Update the specific part that listens to user data
  }

  void setDrawerMaxWidth(double width) {
    drawerMaxWidth = width * 0.85;
  }

  void toggleDrawer() {
    if (animationController.isCompleted) {
      animationController.reverse();
    } else {
      animationController.forward();
    }
    update(['drawer']); // Update the drawer part
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }

  void updateStatistics() {
    if (earnings.isNotEmpty) {
      maxEarning = earnings.reduce((value, element) => value > element ? value : element) + 100;
      minEarning = earnings.reduce((value, element) => value < element ? value : element);
      averageEarning = earnings.reduce((a, b) => a + b) / earnings.length;
    } else {
      maxEarning = 100; // Default when empty
      minEarning = 0;
      averageEarning = 0;
    }
    update(['walletGraph']); // Update the graph when statistics change
  }

  void onPeriodChange(String newPeriod) {
    selectedPeriod = newPeriod;
    updateStatistics();
    update(['walletGraph']);
  }

  void onBarSelected(int? index) {
    selectedBarIndex = index;
    update(['walletGraph']);
  }

  Future<void> signOut(BuildContext context) async {
    final result = await _authController.signOutWithAzureB2C();
    if (result.isSuccess) {
      Navigator.of(context).pop(); // Dismiss the dialog
      accountSetupRepo.storage.erase();
      Get.deleteAll();
      context.go(RouteConstant.login);
    } else {
      showCustomSnackBar(context: context, text: result.message);
    }
  }

  void showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dialog from being dismissed
      builder: (BuildContext context) {
        return Obx(() => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              backgroundColor: Colors.white,
              title: Text(
                AppLocalizations.of(context)!.logout_confirmation,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              content: isLoading.value
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : Text(
                      AppLocalizations.of(context)!.logout_message,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                      ),
                    ),
              actionsPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              actions: isLoading.value
                  ? [] // No actions when loading
                  : [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[300],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop(); // Dismiss the dialog
                        },
                        child: Text(
                          AppLocalizations.of(context)!.cancel,
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                      SizedBox(width: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        ),
                        onPressed: () async {
                          await signOut(context);
                        },
                        child: Text(
                          AppLocalizations.of(context)!.logout_button,
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
            ));
      },
    );
  }
}

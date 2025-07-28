import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:jothidam/app/config/AppConstants.dart';
import 'package:jothidam/app/config/app_size.dart';
import 'package:jothidam/app/core/controllers/init_main_controllers.dart';
import 'package:jothidam/app/core/controllers/jwt_controller.dart';

import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';
import 'package:jothidam/app/features/call_history/presentation/screens/call_history_screen.dart';
import 'package:jothidam/app/features/dashboard/data/models/dashboard_option.dart';
import 'package:jothidam/app/features/wallet/presentation/screens/my_wallet_screen.dart';
import 'package:jothidam/app/features/manage_avalibility/presentation/screens/manage_availability_screen.dart';
import 'package:jothidam/app/features/meetings/presentation/controllers/my_meetings_controller.dart';

import 'package:jothidam/app/config/cache/auth/presentation/screens/login_screen.dart';
import 'package:jothidam/app/features/meetings/presentation/screens/meetings_screen.dart';
import 'package:jothidam/app/config/cache/profile/presentation/screens/manage_profile_screen.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/new_login_screen.dart';
import 'package:signalr_core/signalr_core.dart';

import '../../../../config/cache/account_setup_1/data/model/user_model.dart';
import '../../../../config/cache/account_setup_1/data/repo/account_setup_repo.dart';
import '../../../../config/cache/auth/presentation/controllers/auth_controller.dart';
import '../../../../core/controllers/localization_controller.dart';

class DashboardController extends GetxController
    with GetTickerProviderStateMixin {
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
  bool isDrawerOpened = false;
  HubConnection? connection;

  bool isSignalRConnected = false;
  bool isGotProviderAvailability = false;
  String? youtubeThumbnailLink;

//New Dashboard
  List<DashboardOption> dashboardOptions = [
    DashboardOption(
        name: 'My Meetings',
        imagePath: 'assets/dashboard/meetings.png',
        onTap: () => Get.to(() => const MeetingsScreen())),
    DashboardOption(
        name: 'Update Availability',
        imagePath: 'assets/dashboard/availability.png',
        onTap: () => Get.to(() => ManageAvailabilityScreen())),
    DashboardOption(
        name: 'Call History',
        imagePath: 'assets/dashboard/calling-history.png',
        onTap: () => Get.to(() => CallHistoryScreen())),
    DashboardOption(
        name: 'Earnings',
        imagePath: 'assets/dashboard/earnings.png',
        onTap: () => Get.to(() => const MyWalletScreen())),
    DashboardOption(
        name: 'Update Profile',
        imagePath: 'assets/dashboard/edit-user.png',
        onTap: () => Get.to(() => const ManageProfileScreen())),
  ];

  List<DashboardOption> dashboardOptionsTamil = [
    DashboardOption(
      name: 'என் சந்திப்புகள்',
      imagePath: 'assets/dashboard/meetings.png',
      onTap: () => Get.to(() => const MeetingsScreen()),
    ),
    DashboardOption(
      name: 'கிடைக்கும் நேரத்தை புதுப்பிக்கவும்'.tr,
      imagePath: 'assets/dashboard/availability.png',
      onTap: () => Get.to(() => ManageAvailabilityScreen()),
    ),
    DashboardOption(
      name: 'அழைப்பு வரலாறு'.tr,
      imagePath: 'assets/dashboard/calling-history.png',
      onTap: () => Get.to(() => CallHistoryScreen()),
    ),
    DashboardOption(
      name: 'வருமானம்'.tr,
      imagePath: 'assets/dashboard/earnings.png',
      onTap: () => Get.to(() => const MyWalletScreen()),
    ),
    DashboardOption(
      name: 'சுயவிவரத்தை புதுப்பிக்கவும்'.tr,
      imagePath: 'assets/dashboard/edit-user.png',
      onTap: () => Get.to(() => const ManageProfileScreen()),
    ),
  ];

  @override
  void onInit() async {
    // TODO: implement onInit
    // debug('we are here');
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    animationController.addListener(() {
      slide.value = drawerMaxWidth * animationController.value;
      scale.value = 1 - (animationController.value * 0.2);
    });
    final sc = Get.find<StorageController>();

    isEnglishSelected.value = await sc.getIsEnglishSelected();

    await getData();
    startSignalr();
    getInitialProviderAvailability();
    bool isYoutubeLinkValid = validateYoutubeLink(userModel.youtubeLink);
    if (isYoutubeLinkValid) {
      youtubeThumbnailLink = await getYoutubeThumbnail(userModel.youtubeLink!);
      update(['dashboard']);
    } else {
      youtubeThumbnailLink = null;
    }

//  hubConnection.onclose( (error) => print("Connection Closed"));

    super.onInit();
  }

  void initializeData() async {
    updateStatistics();
    await getData();
    Get.find<MyMeetingsController>().getAllAppointments();
  }

  Future<void> getInitialProviderAvailability() async {
    if (isGotProviderAvailability) {
      return;
    }
    final providerId = StorageController().getStoredId();
    if (providerId != '') {
      final response = await get(Uri.parse(
          '${ApiConstants.baseUrl}/provider/ProviderProfile/GetProviderAvailabilityStats/$providerId'));

      log('response : ${response.body}');
      Map<String, dynamic> data = jsonDecode(response.body);

      bool providerAvailability = data['resultData']['isAvailable'] as bool;
      log('Provider status : $providerAvailability');
      Get.find<MyMeetingsController>().isAvailable.value = providerAvailability;
      isGotProviderAvailability = true;
    }
  }

  Future<void> startSignalr() async {
    // if (isSignalRConnected) {
    //   return;
    // }
    log('Starting signal r');
    final providerId = StorageController().getStoredId();
    if (providerId == '') {
      log('No Provider id found, closing signal R');
      return;
    }
    try {
      final String url =
          "https://consumercanadadev-hkhncfbeeudvbvcv.canadacentral-01.azurewebsites.net/aarudam/providerConnection?providerId=$providerId";

      connection = HubConnectionBuilder()
          .withUrl(
            url,
            HttpConnectionOptions(
              skipNegotiation: true,
              transport: HttpTransportType.webSockets,
            ),
          )
          .withAutomaticReconnect()
          .build();

      await connection!.start()!.timeout(const Duration(seconds: 15));

      log("Connection started");
      isSignalRConnected = true;
    } catch (e) {
      log('error in signal r');
      log(e.toString());
    }
  }

  void changeLanguage(String languageCode, String countryCode) {
    // loCont.changeLanguage(langCode);
    final storageController = Get.find<StorageController>();
    var locale = Locale(languageCode, countryCode);
    Get.updateLocale(locale);
    storageController.setCountryLocale(countryCode);
    storageController.setLanguageLocale(languageCode);

    isEnglishSelected.value = languageCode == 'en';
    storageController.setIsEnglishSelected(isEnglishSelected.value);

    // isEnglishSelected.value = (langCode == 'en');
  }

  Future<void> getData() async {
    await _authController.getDataUser();
    userModel = await accountSetupRepo.readUserData();
    StorageController().saveUserInfo(userModel);
    update(['userData']); // Update the specific part that listens to user data
    update(['userInfo']); // Update the specific part that listens to user data
    update(['dashboard']);
  }

  void setDrawerMaxWidth(double width) {
    drawerMaxWidth = width * 0.85;
  }

  void toggleDrawer() {
    if (animationController.isCompleted) {
      isDrawerOpened = false;

      animationController.reverse();
    } else {
      isDrawerOpened = true;
      animationController.forward();
    }
    log('is drawer open : $isDrawerOpened');
    update(['drawer']); // Update the drawer part
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }

  void updateStatistics() {
    if (earnings.isNotEmpty) {
      maxEarning = earnings
              .reduce((value, element) => value > element ? value : element) +
          100;
      minEarning = earnings
          .reduce((value, element) => value < element ? value : element);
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

  Future<void> signOut() async {
    Get.back();
    await Future.delayed(const Duration(milliseconds: 500));

    Get.dialog(DialogPopup(
      showHeader: false,
      text: 'Logging out...',
      canCancel: false,
      showProgressIndicator: true,
    ));
    accountSetupRepo.storage.erase();

    await Future.delayed(const Duration(milliseconds: 2000));
    Get.back();
    if (Get.find<DashboardController>().isDrawerOpened) {
      Get.find<DashboardController>().toggleDrawer();
    }

    await Future.delayed(const Duration(milliseconds: 500));
    await InitMainControllers().initMainControllers();
    final LocalizationController localizationController = Get.find();
    final storageController = Get.find<StorageController>();
    Get.offAll(() => NewLoginScreen());

    // final result = await _authController.signOutWithAzureB2C();

    // if (result.isSuccess) {

    //   await Future.delayed(const Duration(milliseconds: 500));
    //   // Get.deleteAll();
    //   // Get.offAll(() => LoginScreen());

    // } else {
    //   await Future.delayed(const Duration(milliseconds: 500));
    //   Get.find<DashboardController>().toggleDrawer();

    //   accountSetupRepo.storage.erase();
    //   await Future.delayed(const Duration(milliseconds: 500));

    //   Get.offAll(LoginScreen());
    // }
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
                'confirmLogout'.tr,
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
                      'areYouSureLogout'.tr,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                      ),
                    ),
              actionsPadding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              actions: isLoading.value
                  ? [] // No actions when loading
                  : [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[300],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 10),
                        ),
                        onPressed: () {
                          Get.back(); // Dismiss the dialog
                        },
                        child: Text(
                          'cancel'.tr,
                          style: const TextStyle(color: Colors.black),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 10),
                        ),
                        onPressed: () async {
                          signOut();
                        },
                        child: Text(
                          'logout'.tr,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
            ));
      },
    );
  }

  bool validateYoutubeLink(String? link) {
    if (link == null || link.trim().isEmpty) {
      return false;
    }

    RegExp youtubeRegex = RegExp(
      r'^(https?:\/\/)?(www\.|m\.)?(youtube\.com|youtu\.be)\/(watch\?v=|embed\/|v\/|shorts\/)?([a-zA-Z0-9_-]{11})(\S+)?$',
      caseSensitive: false,
    );

    return youtubeRegex.hasMatch(link);
  }

  String? extractYoutubeVideoId(String url) {
    RegExp regExp = RegExp(
      r'^.*((youtu.be\/)|(v\/)|(\/)|(\/u\/\w\/)|(embed\/)|(watch\?))\??v?=?([^#&?]*).*',
      caseSensitive: false,
    );

    if (!regExp.hasMatch(url)) return null;

    Match match = regExp.firstMatch(url)!;
    String? id = match.group(8);

    if (id != null && id.length == 11) return id;

    return null;
  }

  Future<String?> getYoutubeThumbnail(String youtubeUrl) async {
    if (youtubeUrl.isEmpty) {
      return null;
    }
    try {
      String? videoId = extractYoutubeVideoId(youtubeUrl);
      if (videoId == null) return null;

      String thumbnailUrl = 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';

      final response = await head(Uri.parse(thumbnailUrl));
      if (response.statusCode == 200) {
        return thumbnailUrl;
      } else {
        return 'https://img.youtube.com/vi/$videoId/mqdefault.jpg';
      }
    } catch (e) {
      log('Error fetching YouTube thumbnail: $e');
      return null;
    }
  }

  Future<ImageProvider?> loadYoutubeThumbnailImage(String youtubeUrl) async {
    String? thumbnailUrl = await getYoutubeThumbnail(youtubeUrl);
    if (thumbnailUrl == null) return null;

    try {
      return NetworkImage(thumbnailUrl);
    } catch (e) {
      log('Error loading thumbnail image: $e');
      return null;
    }
  }
}

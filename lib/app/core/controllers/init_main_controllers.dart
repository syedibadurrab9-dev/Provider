import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:jothidam/app/config/AppConstants.dart';
import 'package:jothidam/app/config/firebase_options.dart';
import 'package:jothidam/app/core/controllers/jwt_controller.dart';
import 'package:jothidam/app/core/controllers/localization_controller.dart';

import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/core/helpers/api/api_client.dart';
import 'package:jothidam/app/core/push.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/repo/account_setup_repo.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/controllers/account_setup_controller.dart';
import 'package:jothidam/app/features/account_setup_2/presentation/controllers/setup_account_controller_2.dart';
import 'package:jothidam/app/features/app_intro/presentation/controller/splash_screen_controller.dart';
import 'package:jothidam/app/features/meetings/presentation/controllers/my_meetings_controller.dart';
import 'package:jothidam/app/config/cache/auth/data/repo/auth_repo.dart';
import 'package:jothidam/app/config/cache/auth/presentation/controllers/auth_controller.dart';
import 'package:jothidam/app/features/call_history/presentation/controllers/call_history_controller.dart';
import 'package:jothidam/app/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:jothidam/app/features/manage_avalibility/presentation/controllers/manage_availability_controller.dart';
import 'package:jothidam/app/config/cache/profile/presentation/controllers/profile_cotroller.dart';

class InitMainControllers {
  Future<void> initMainControllers() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    Get.put(SplashScreenController(), permanent: true);

    Get.lazyPut(() => GetStorage(), fenix: true);
    Get.lazyPut(() => StorageController(), fenix: true);

    await Get.find<StorageController>().initStorage();
    Get.lazyPut(() => LocalizationController(), fenix: true);
    Get.lazyPut(
        () => ApiClient(appBaseUrl: ApiConstants.baseUrl, storage: Get.find()),
        fenix: true);
    Get.put(JWTController(), permanent: true);

    Get.put(MyMeetingsController(), permanent: true);
    Get.lazyPut(() => AuthRepo(apiClient: Get.find(), storage: Get.find()),
        fenix: true);
    Get.put(AccountSetupRepo(apiClient: Get.find(), storage: Get.find()),
        permanent: true);

    Get.lazyPut(() => AuthController(), fenix: true);

    Get.put(AccountSetupProviderController(), permanent: true);
    Get.put(AccountSetupProviderController2(), permanent: true);
    Get.lazyPut(() => ManageAvailabilityController(), fenix: true);
    Get.lazyPut(() => ProfileController(), fenix: true);
    Get.put(
      DashboardController(),
      permanent: true,
    );
    Get.lazyPut(() => LocalizationController(), fenix: true);
    Get.lazyPut(() => CallHistoryController(), fenix: true);

    PushNotificationService pushNotificationService = PushNotificationService();

    pushNotificationService.initializeLocalNotifications();
    await pushNotificationService.initialize();
  }
}

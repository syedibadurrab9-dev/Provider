import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:jothidam/controllers/account_setup_controller.dart';
import 'package:jothidam/controllers/auth_controller.dart';
import 'package:jothidam/controllers/dashboard_controller.dart';
import 'package:jothidam/controllers/profile_cotroller.dart';
import 'package:jothidam/controllers/setup_account_controller_2.dart';
import 'package:jothidam/data/api/api_client.dart';
import 'package:jothidam/data/helper/push.dart';
import 'package:jothidam/data/respository/account_setup_repo.dart';
import 'package:jothidam/data/respository/auth_repo.dart';
import 'package:jothidam/views/call_history.dart';
import 'package:jothidam/views/dashboard/dashboard_screen.dart';
import 'package:jothidam/utilities/AppConstants.dart';
import 'package:jothidam/views/accountSetup/account_setup_2.dart';
import 'package:jothidam/views/manage_availability.dart';
import 'package:jothidam/views/appointment/my_meetings.dart';

import '../../controllers/call_conroller.dart';
import '../../controllers/language_controller.dart';
import '../../controllers/manage_availability_controller.dart';
import '../../controllers/my_meetings_controller.dart';
import '../../firebase_options.dart';
import '../../transaction_details.dart';
import '../../views/accountSetup/account_setup.dart';
import '../../views/accountSetup/set_availability.dart';
import '../../views/accountSetup/set_charges.dart';
import '../../views/accountSetup/terms_and_condition.dart';
import '../../views/accountSetup/verification_success.dart';
import '../../views/agora.dart';
import '../../views/appointment/appointment_list.dart';
import '../../views/authFlow/login_screen.dart';
import '../../views/authFlow/otp_okay_Screen.dart';
import '../../views/authFlow/verify_otp_screen.dart';
import '../../views/dashboard/dashboard_screen.dart';
import '../../views/profile/manage_profile.dart';
import '../../views/splashScreen/splash_screen.dart';
import '../../views/video/call_receive_screen.dart';
import '../../views/video/recieving_video.dart';
import '../../views/video/video_stream.dart';

Future<void> init() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await GetStorage.init();
  Get.put(GetStorage(), permanent: true);
  MyBindings bindings = MyBindings();

  await bindings.dependencies();
  // requestPermission();
  // notificationSetup();
}

class GoRouterInitialize {
  Future<GoRouter> initializeRouter() async {
    String initialRoute = RouteConstant.splashScreen;

    return GoRouter(
      initialLocation: initialRoute,
      routes: [
        _buildPageRoute(
          path: RouteConstant.login,
          name: RouteConstant.login,
          screen: LoginScreen(),
        ),
        _buildPageRoute(
          path: RouteConstant.dashboard,
          name: RouteConstant.dashboard,
          screen: DashboardScreen(),
        ),
        _buildPageRoute(
          path: RouteConstant.verifyOtp,
          name: RouteConstant.verifyOtp,
          screen: const VerifyOtpScreen(),
        ),
        _buildPageRoute(
          path: RouteConstant.verificationSuccessPage,
          name: RouteConstant.verificationSuccessPage,
          screen: const VerificationSuccessPage(),
        ),
        _buildPageRoute(
          path: RouteConstant.verifyOtpOkay,
          name: RouteConstant.verifyOtpOkay,
          screen: const OtpOkayScreen(),
        ),
        _buildPageRoute(
          path: RouteConstant.accountSetup,
          name: RouteConstant.accountSetup,
          screen: const AccountSetupProvider(),
        ),
        _buildPageRoute(
          path: RouteConstant.accountSetup2,
          name: RouteConstant.accountSetup2,
          screen: const AccountSetupProvider2(),
        ),
        _buildPageRoute(
          path: RouteConstant.verifySuccessScreen,
          name: RouteConstant.verifySuccessScreen,
          screen: const OtpOkayScreen(),
        ),
        _buildPageRoute(
          path: RouteConstant.termsAndConditions,
          name: RouteConstant.termsAndConditions,
          screen: const TermsAndConditions(),
        ),
        _buildPageRoute(
          path: RouteConstant.setCharges,
          name: RouteConstant.setCharges,
          screen: SetChargesScreen(),
        ),
        _buildPageRoute(
          path: RouteConstant.splashScreen,
          name: RouteConstant.splashScreen,
          screen: SplashScreen(),
        ),
        _buildPageRoute(
          path: RouteConstant.setAvailability,
          name: RouteConstant.setAvailability,
          screen: SetAvailabilityScreen(),
        ),
        _buildPageRoute(
          path: RouteConstant.callHistory,
          name: RouteConstant.callHistory,
          screen: CallHistoryPage(),
        ),
        _buildPageRoute(
          path: RouteConstant.myMeetings,
          name: RouteConstant.myMeetings,
          screen: MyMeetingsPage(),
        ),
        _buildPageRoute(
          path: RouteConstant.transactionDetail,
          name: RouteConstant.transactionDetail,
          screen: TransactionPage(),
        ),
        _buildPageRoute(
          path: RouteConstant.manageAvailability,
          name: RouteConstant.manageAvailability,
          screen: ManageAvailabilityScreen(),
        ),
        _buildPageRoute(
          path: RouteConstant.manageProfile,
          name: RouteConstant.manageProfile,
          screen: const ManageProfile(),
        ),
        _buildPageRoute(
          path: RouteConstant.videoPage,
          name: RouteConstant.videoPage,
          screen: VideoCallPage(),
        ),
        _buildPageRoute(
          path: RouteConstant.videoStreamScreen,
          name: RouteConstant.videoStreamScreen,
          screen: VideoStreamScreen(),
        ),
        _buildPageRoute(
          path: RouteConstant.receivingCall,
          name: RouteConstant.receivingCall,
          screen: const ReceivingCall(),
        ),
        _buildPageRoute(
          path: RouteConstant.callScreen,
          name: RouteConstant.callScreen,
          screen: CallScreen(),
        ),
      ],
    );
  }

  // Function to build each route with a custom transition
  GoRoute _buildPageRoute({required String path, required String name, required Widget screen}) {
    return GoRoute(
      path: path,
      name: name,
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: screen,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Fade transition
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        );
      },
    );
  }
}

//
class MyBindings implements Bindings {
  @override
  Future<void> dependencies() async {
    Get.lazyPut(() => ApiClient(appBaseUrl: ApiConstants.BASE_URL, storage: Get.find()),
        fenix: true);
    Get.lazyPut(() => AuthRepo(apiClient: Get.find(), storage: Get.find()), fenix: true);
    Get.lazyPut(() => AccountSetupRepo(apiClient: Get.find(), storage: Get.find()), fenix: true);
    Get.lazyPut(() => AuthController(), fenix: true);
    Get.lazyPut(() => AccountSetupProviderController(), fenix: true);
    Get.lazyPut(() => AccountSetupProviderController2(), fenix: true);
    Get.lazyPut(() => ManageAvailabilityController(), fenix: true);
    Get.lazyPut(() => ProfileController(), fenix: true);
    Get.lazyPut(() => DashboardController(), fenix: true);
    Get.lazyPut(() => LocalizationController(), fenix: true);
    Get.lazyPut(() => CallHistoryController(), fenix: true);
    Get.lazyPut(() => MyMeetingsController(), fenix: true);

    // Get.lazyPut(() => MeditationFlowController());
  }
}

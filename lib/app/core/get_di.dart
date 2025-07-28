// // import 'package:firebase_core/firebase_core.dart';
// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';
// // import 'package:get/get.dart';
// // import 'package:get_storage/get_storage.dart';
// // import 'package:go_router/go_router.dart';
// // import 'package:jothidam/app/core/screens/feature_under_development_screen.dart';
// // import 'package:jothidam/app/features/calling/presentation/screens/incoming_call_screen.dart';
// // import 'package:jothidam/app/features/account_setup_1/presentation/controllers/account_setup_controller.dart';
// // import 'package:jothidam/app/features/auth/presentation/controllers/auth_controller.dart';
// // import 'package:jothidam/app/features/dashboard/presentation/controllers/dashboard_controller.dart';
// // import 'package:jothidam/app/features/profile/presentation/controllers/profile_cotroller.dart';
// // import 'package:jothidam/app/features/account_setup_2/presentation/controllers/setup_account_controller_2.dart';
// // import 'package:jothidam/app/core/controllers/storage_controller.dart';

// // import 'package:jothidam/app/core/helpers/api/api_client.dart';
// // import 'package:jothidam/app/features/account_setup_1/data/repo/account_setup_repo.dart';
// // import 'package:jothidam/app/features/auth/data/repo/auth_repo.dart';

// // import 'package:jothidam/app/config/AppConstants.dart';
// // import 'package:jothidam/app/features/account_setup_2/presentation/screens/account_setup_2.dart';
// // import 'package:jothidam/app/features/appointments/presentation/screens/meetings_screen.dart';
// // import 'package:jothidam/app/features/dashboard/presentation/screens/dashboard_screen.dart';
// // import 'package:jothidam/app/features/manage_avalibility/presentation/screens/manage_availability_screen.dart';

// // import '../features/call_history/presentation/controllers/call_history_controller.dart';
// // import 'controllers/localization_controller.dart';
// // import '../features/manage_avalibility/presentation/controllers/manage_availability_controller.dart';
// // import '../features/appointments/presentation/controllers/my_meetings_controller.dart';
// // import '../config/firebase_options.dart';
// // import '../features/earnings/presentation/screens/transaction_details_screen.dart';
// // import '../features/account_setup_1/presentation/screens/account_setup.dart';
// // import '../features/account_setup_1/presentation/screens/set_availability.dart';
// // import '../features/account_setup_2/presentation/screens/set_charges.dart';
// // import '../features/account_setup_2/presentation/screens/terms_and_condition.dart';
// // import '../features/account_setup_2/presentation/screens/verification_success.dart';
// // import '../features/auth/presentation/screens/login_screen.dart';
// // import '../features/auth/presentation/screens/otp_okay_Screen.dart';
// // import '../features/auth/presentation/screens/verify_otp_screen.dart';
// // import '../features/profile/presentation/screens/manage_profile_screen.dart';
// // import '../features/app_intro/presentation/screens/splash_screen.dart';

// // Future<void> init() async {
// //   WidgetsFlutterBinding.ensureInitialized();
// //   SystemChrome.setPreferredOrientations([
// //     DeviceOrientation.portraitUp,
// //   ]);
// //   WidgetsFlutterBinding.ensureInitialized();
// //   await Firebase.initializeApp(
// //     options: DefaultFirebaseOptions.currentPlatform,
// //   );
// //   await GetStorage.init();
// //   Get.put(GetStorage(), permanent: true);
// //   MyBindings bindings = MyBindings();

// //   await bindings.dependencies();
// //   // requestPermission();
// //   // notificationSetup();
// // }

// // class GoRouterInitialize {
// //   Future<GoRouter> initializeRouter({bool? fromCall}) async {
// //     String initialRoute = '';
// //     if(fromCall == null){
// // initialRoute = RouteConstant.splashScreen;
// //     }
// //     else {
// //       initialRoute = RouteConstant.dashboard;
// //     }

// //     return GoRouter(
// //       initialLocation: initialRoute,
// //       routes: [
// //         _buildPageRoute(
// //           path: RouteConstant.login,
// //           name: RouteConstant.login,
// //           screen: LoginScreen(),
// //         ),
// //         _buildPageRoute(
// //           path: RouteConstant.dashboard,
// //           name: RouteConstant.dashboard,
// //           screen: DashboardScreen(),
// //         ),
// //         _buildPageRoute(
// //           path: RouteConstant.verifyOtp,
// //           name: RouteConstant.verifyOtp,
// //           screen: const VerifyOtpScreen(),
// //         ),
// //         _buildPageRoute(
// //           path: RouteConstant.verificationSuccessPage,
// //           name: RouteConstant.verificationSuccessPage,
// //           screen: const VerificationSuccessPage(),
// //         ),
// //         _buildPageRoute(
// //           path: RouteConstant.verifyOtpOkay,
// //           name: RouteConstant.verifyOtpOkay,
// //           screen: const OtpOkayScreen(),
// //         ),
// //         _buildPageRoute(
// //           path: RouteConstant.accountSetup,
// //           name: RouteConstant.accountSetup,
// //           screen: const AccountSetupProvider(),
// //         ),
// //         _buildPageRoute(
// //           path: RouteConstant.accountSetup2,
// //           name: RouteConstant.accountSetup2,
// //           screen: const AccountSetupProvider2(),
// //         ),
// //         _buildPageRoute(
// //           path: RouteConstant.verifySuccessScreen,
// //           name: RouteConstant.verifySuccessScreen,
// //           screen: const OtpOkayScreen(),
// //         ),
// //         _buildPageRoute(
// //           path: RouteConstant.termsAndConditions,
// //           name: RouteConstant.termsAndConditions,
// //           screen: const TermsAndConditions(),
// //         ),
// //         _buildPageRoute(
// //           path: RouteConstant.setCharges,
// //           name: RouteConstant.setCharges,
// //           screen: SetChargesScreen(),
// //         ),
// //         _buildPageRoute(
// //           path: RouteConstant.splashScreen,
// //           name: RouteConstant.splashScreen,
// //           screen: const SplashScreen(),
// //         ),
// //         _buildPageRoute(
// //           path: RouteConstant.setAvailability,
// //           name: RouteConstant.setAvailability,
// //           screen: const SetAvailabilityScreen(),
// //         ),
// //         // _buildPageRoute(
// //         //   path: RouteConstant.callHistory,
// //         //   name: RouteConstant.callHistory,
// //         //   screen: CallHistoryScreen(),
// //         // ),
// //         _buildPageRoute(
// //           path: RouteConstant.myMeetings,
// //           name: RouteConstant.myMeetings,
// //           screen: const MeetingsScreen(),
// //         ),
// //         _buildPageRoute(
// //           path: RouteConstant.transactionDetail,
// //           name: RouteConstant.transactionDetail,
// //           screen: const TransactionDetailsScreen(),
// //         ),
// //         _buildPageRoute(
// //           path: RouteConstant.manageAvailability,
// //           name: RouteConstant.manageAvailability,
// //           screen: ManageAvailabilityScreen(),
// //         ),
// //         _buildPageRoute(
// //           path: RouteConstant.manageProfile,
// //           name: RouteConstant.manageProfile,
// //           screen: const ManageProfileScreen(),
// //         ),
// //         // _buildPageRoute(
// //         //   path: RouteConstant.receivingCall,
// //         //   name: RouteConstant.receivingCall,
// //         //   screen: const ReceivingCall(
// //         //     consumerId: 'B65D423C-461E-4C25-B74E-FD9DAF0939E2',
// //         //     providerId: '11710E3F-352F-419D-DC9C-08DCE892221B',
// //         //   ),
// //         // ),
// //         //?Custom Screens
// //         // _buildPageRoute(
// //         //   path: RouteConstant.customReceivingCall,
// //         //   name: RouteConstant.customReceivingCall,
// //         //   screen: const CustomReceivingCallScreen(
// //         //     consumerId: 'B65D423C-461E-4C25-B74E-FD9DAF0939E2',
// //         //     providerId: '11710E3F-352F-419D-DC9C-08DCE892221B',
// //         //   ),
// //         // ),
// //         // _buildPageRoute(
// //         //     path: RouteConstant.customIncomingCallScreen,
// //         //     name: RouteConstant.customIncomingCallScreen,
// //         //     screen: const CustomIncomingCallScreen()),

// //         // _buildPageRoute(
// //         //     path: RouteConstant.customInitCallFromNotification,
// //         //     name: RouteConstant.customInitCallFromNotification,
// //         //     screen: const CustomInitCallFromNotification()),

// //         _buildPageRoute(
// //             path: RouteConstant.customIncomingInitScreen,
// //             name: RouteConstant.customIncomingInitScreen,
// //             screen: IncomingCallScreen()),
// //         _buildPageRoute(
// //             path: RouteConstant.customUnderDevelopmentScreen,
// //             name: RouteConstant.customUnderDevelopmentScreen,
// //             screen: const FeatureUnderDevelopmentScreen()),
// //       ],
// //     );
// //   }

// //   // Function to build each route with a custom transition
// //   GoRoute _buildPageRoute(
// //       {required String path, required String name, required Widget screen}) {
// //     return GoRoute(
// //       path: path,
// //       name: name,
// //       pageBuilder: (context, state) {
// //         return CustomTransitionPage(
// //           key: state.pageKey,
// //           child: screen,
// //           transitionsBuilder: (context, animation, secondaryAnimation, child) {
// //             // Fade transition
// //             return FadeTransition(
// //               opacity: animation,
// //               child: child,
// //             );
// //           },
// //         );
// //       },
// //     );
// //   }
// // }

// // //
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';

// import 'package:jothidam/app/config/AppConstants.dart';
// import 'package:jothidam/app/core/controllers/localization_controller.dart';
// import 'package:jothidam/app/core/controllers/storage_controller.dart';
// import 'package:jothidam/app/core/helpers/api/api_client.dart';
// import 'package:jothidam/app/features/account_setup_1/data/repo/account_setup_repo.dart';
// import 'package:jothidam/app/features/account_setup_1/presentation/controllers/account_setup_controller.dart';
// import 'package:jothidam/app/features/account_setup_2/presentation/controllers/setup_account_controller_2.dart';
// import 'package:jothidam/app/features/appointments/presentation/controllers/my_meetings_controller.dart';
// import 'package:jothidam/app/features/auth/presentation/controllers/auth_controller.dart';
// import 'package:jothidam/app/features/call_history/presentation/controllers/call_history_controller.dart';
// import 'package:jothidam/app/features/dashboard/presentation/controllers/dashboard_controller.dart';
// import 'package:jothidam/app/features/manage_avalibility/presentation/controllers/manage_availability_controller.dart';
// import 'package:jothidam/app/features/profile/presentation/controllers/profile_cotroller.dart';

// import '../features/auth/data/repo/auth_repo.dart';

// class initCoreCotrollers {
//   Future<void> initCoreDependencies() async {
//     // Get.lazyPut(() => MeditationFlowController());
//   }
// }

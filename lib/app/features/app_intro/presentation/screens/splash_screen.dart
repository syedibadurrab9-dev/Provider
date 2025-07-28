import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/features/app_intro/presentation/controller/splash_screen_controller.dart';
import 'package:jothidam/app/features/app_intro/presentation/widgets/status_loading_widget.dart';

import 'package:jothidam/app/config/cache/auth/data/models/login_model.dart';

import 'package:jothidam/app/config/cache/auth/presentation/screens/login_screen.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/new_login_screen.dart';

import '../../../../config/cache/auth/presentation/controllers/auth_controller.dart';
import '../../../../config/cache/auth/data/repo/auth_repo.dart';
import '../../../../config/app_utilities.dart';
import '../../../../config/colorconstant.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController
      _animationController; // 'late' ensures it's initialized in initState
  late Animation<double> _fadeAnimation; // Ensure it's initialized later
  late Animation<double> _scaleAnimation; // Ensure it's initialized later
  late AnimationController statusWidgetController;
  late Animation<double> statusWidgetAnimation;

  LoginModel _loginModel = LoginModel();
  final AuthRepo _authRepo = Get.find();

  // final AccountSetupRepo _accountSetupRepo = Get.find();
  AuthController cont = Get.find();
  final splashController = Get.find<SplashScreenController>();

  @override
  void initState() {
    statusWidgetController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));

    statusWidgetAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(statusWidgetController);
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Initialize animations in initState to avoid null issues
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeIn,
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );

    _animationController.forward().then((value) async {
      await Future.delayed(const Duration(seconds: 1));
      splashController.showLoaderWidget.value = true;
      splashController.statusText.value = 'Checking Connection';

      statusWidgetController.forward();

      splashController.checkInternetConnectivity(getData);
    });
    super.initState();
  }

  void getData() async {
    // _authRepo.deleteTokenData();

    // Read token data first before calling getDataUser
    String token = _authRepo.readTokenData() ?? '';
    if (token == '') {
      // Navigate to login if no token exists
      // Get.offAll(() => LoginScreen());
      // await Get.find<AuthController>().signInWithAzureB2C(context);
      Get.offAll(() => NewLoginScreen());
    } else {
      await cont.validateUser();
      _loginModel = cont.loginModel;
      if (_loginModel.email == null || _loginModel.email == '') {
        _authRepo.storage.erase();
        //  Get.deleteAll();
        // Get.offAll(() => LoginScreen());
        Get.offAll(() => NewLoginScreen());
      }
      // debug(_userModel);
      // _accountSetupRepo.saveUserData(_userModel);

      // Use a timer to wait before navigation
      else {
        Timer(const Duration(seconds: 0), () async {
          await determineUserNavigationPath(_loginModel);
          if (mounted) {
            // debug("path pathpath $path");
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    statusWidgetController.dispose(); // Clean up the controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.kAppGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Obx(
          () => Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Stack(children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 35),
                        child: Image.asset(
                          'assets/wallet/wallet_header_image.png',
                        ),
                      ), // Astrology logo or icon
                      const SizedBox(height: 20),
                      // App name or title
                      const Text(
                        'Astrologers App',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),

                      const Text(
                        'Your journey to the stars',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  splashController.showLoaderWidget.value
                      ? Positioned(
                          left: 0,
                          right: 0,
                          top: MediaQuery.of(context).size.height * 0.9,
                          child: FadeTransition(
                              opacity: statusWidgetAnimation,
                              child: StatusLoadingWidget(
                                message: splashController.statusText.value,
                              )),
                        )
                      : const SizedBox.shrink(),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Example main screen to navigate to after splash screen

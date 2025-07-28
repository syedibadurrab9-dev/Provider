import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:jothidam/data/model/login_model.dart';
import 'package:jothidam/utilities/AppConstants.dart';
import 'package:jothidam/utilities/debug.dart';
import 'package:jothidam/utilities/images.dart';

import '../../controllers/auth_controller.dart';
import '../../data/respository/auth_repo.dart';
import '../../utilities/app_utilities.dart';
import '../../utilities/colorconstant.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController; // 'late' ensures it's initialized in initState
  late Animation<double> _fadeAnimation; // Ensure it's initialized later
  late Animation<double> _scaleAnimation; // Ensure it's initialized later

  LoginModel _loginModel = LoginModel();
  final AuthRepo _authRepo = Get.find();
  // final AccountSetupRepo _accountSetupRepo = Get.find();
  AuthController cont = Get.find();

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    // Initialize animations in initState to avoid null issues
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeIn,
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );

    // Start the animation
    _animationController.forward();
    getData();
    // Navigate to the next screen after 3 seconds
  }

  void getData() async {
    // _authRepo.deleteTokenData();

    // Read token data first before calling getDataUser
    String token = _authRepo.readTokenData() ?? '';
    if (token == '') {
      // Navigate to login if no token exists
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Timer(
          const Duration(seconds: 3),
          () {
            context.go(RouteConstant.login);
          },
        );
      });
    } else {
      // If token exists, fetch user data
      // _accountSetupRepo.deleteUserData();

      // await cont.getDataUser();
      await cont.validateUser(context);
      _loginModel = cont.loginModel;
      if (_loginModel.email == null || _loginModel.email == '') {
        _authRepo.storage.erase();
        Get.deleteAll();
        context.go(RouteConstant.login);
      }
      // debug(_userModel);
      // _accountSetupRepo.saveUserData(_userModel);

      // Use a timer to wait before navigation
      else {
        Timer(const Duration(seconds: 3), () async {
          String path = await determineUserNavigationPath(_loginModel);
          if (mounted) {
            debug("path pathpath $path");
            context.go(path);
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose(); // Clean up the controller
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
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    ImagesPng.loginLogo,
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
                  // Tagline or brief description
                  const Text(
                    'Your journey to the stars',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Example main screen to navigate to after splash screen

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:jothidam/app/config/cache/auth/data/models/login_model.dart';
import 'package:jothidam/app/config/cache/auth/presentation/screens/login_screen.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/new_login_screen.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../../../config/cache/auth/presentation/controllers/auth_controller.dart';
import '../../../../config/cache/auth/data/repo/auth_repo.dart';
import '../../../../config/app_utilities.dart';
import '../../../../config/colorconstant.dart';

class GoingToDashboardDialog extends StatefulWidget {
  const GoingToDashboardDialog({super.key});

  @override
  _GoingToDashboardDialogState createState() => _GoingToDashboardDialogState();
}

class _GoingToDashboardDialogState extends State<GoingToDashboardDialog> {
  LoginModel _loginModel = LoginModel();
  final AuthRepo _authRepo = Get.find();

  // final AccountSetupRepo _accountSetupRepo = Get.find();
  AuthController cont = Get.find();

  @override
  void initState() {
    super.initState();

    getData();
  }

  void getData() async {
    String token = _authRepo.readTokenData() ?? '';
    if (token == '') {
      // Get.offAll(() => LoginScreen());
      Get.offAll(() => NewLoginScreen());
    } else {
      await cont.validateUser();
      _loginModel = cont.loginModel;
      if (_loginModel.email == null || _loginModel.email == '') {
        _authRepo.storage.erase();

        // Get.offAll(() => LoginScreen());
        Get.offAll(() => NewLoginScreen());
      } else {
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
  Widget build(BuildContext context) {
    return Center(
      child: LoadingAnimationWidget.flickr(
          leftDotColor: AppColors.kRoyalBlue,
          rightDotColor: AppColors.kBlue,
          size: 40),
    );
  }
}

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/features/account_setup_2/presentation/screens/account_setup_2.dart';

import '../controllers/setup_account_controller_2.dart';
import '../../../../config/cache/auth/data/models/login_model.dart';
import '../../../../config/cache/auth/data/repo/auth_repo.dart';
import '../../../../config/colorconstant.dart';
import '../../../../core/widgets/customButtonGradient.dart';

class VerificationSuccessPage extends StatefulWidget {
  const VerificationSuccessPage({
    super.key,
  });

  @override
  State<VerificationSuccessPage> createState() =>
      _VerificationSuccessPageState();
}

class _VerificationSuccessPageState extends State<VerificationSuccessPage> {
  bool isVerified = true; //TODO: change to false later

  String name = '';
  final AuthRepo _authRepo = Get.find();
  LoginModel _loginModel = LoginModel();

  @override
  void initState() {
    getData();
    super.initState();
  }

  void getData() async {
    _loginModel = await _authRepo.readLoginModel();

    // debug("we are in verification $_loginModel");
    // debug(_loginModel.status == "Approved");
    if (_loginModel.status == "Approved") {
      isVerified = true;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PopScope(
        canPop: false,
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.PADDING_SIZE_16,
              vertical: Dimensions.PADDING_SIZE_16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Stack(
                children: [
                  Image.asset(
                    'assets/account_setup/pending_verification.gif',

                    // height: 120
                  ),
                  if (isVerified)
                    Positioned(
                        right: 100,
                        child: Image.asset(
                          'assets/account_setup/verification_done_badge.gif',
                          height: 70,
                        ))
                ],
              ),
              Dimensions.PADDING_SIZE_32.spaceY,
              // Custom icon
              Text(
                'Hello $name',
                style: FontSize.txt24_600,
              ),
              Dimensions.PADDING_SIZE_10.spaceY,
              isVerified
                  ? Column(
                      children: [
                        const Text(
                          'Verification Successful',
                          style: FontSize.txt24_600,
                        ),
                        Dimensions.PADDING_SIZE_10.spaceY,
                        Text(
                          'Your profile has been verified successfully.',
                          textAlign: TextAlign.center,
                          style: FontSize.txt16_400.copyWith(
                              color: AppColors.kGrey.withOpacity(0.7)),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        const Text(
                          'Pending Verification',
                          style: FontSize.txt24_600,
                        ),
                        Dimensions.PADDING_SIZE_10.spaceY,
                        Text(
                          'Your profile is currently being verified.',
                          textAlign: TextAlign.center,
                          style: FontSize.txt16_400.copyWith(
                              color: AppColors.kGrey.withOpacity(0.7)),
                        ),
                      ],
                    ),
              const Spacer(),
              CustomButtonGradient(
                onTap: () {
                  if (isVerified) {
                    AccountSetupProviderController2 cont = Get.find();
                    cont.getUserData();
                    Get.offAll(() => const AccountSetupProvider2());
                  } else {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(15.0), // Rounded corners
                          ),
                          title: const Text(
                            'Profile Verification in Progress',
                            style: TextStyle(
                              fontSize: 20.0,
                              fontWeight: FontWeight.bold,
                              color:
                                  Colors.blueAccent, // Custom color for title
                            ),
                          ),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            // To minimize height
                            children: [
                              Icon(
                                Icons.verified_user,
                                size: 40.0,
                                color: isVerified
                                    ? Colors.blueAccent
                                    : Colors.red, // Icon above text
                              ),
                              const SizedBox(height: 10.0),
                              // Space between icon and text
                              const Text(
                                'Your profile is currently being verified. Please wait for the process to complete before proceeding.',
                                textAlign: TextAlign.center,
                                // Align text to center
                                style: TextStyle(
                                    fontSize: 16.0), // Custom font size
                              ),
                            ],
                          ),
                          actions: <Widget>[
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 10.0, horizontal: 20.0),
                                // Button padding
                                backgroundColor: Colors.blueAccent,
                                // Button color
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      10.0), // Rounded button
                                ),
                              ),
                              child: Text(
                                'Stay on Page',
                                style: FontSize.txt12_400
                                    .copyWith(color: AppColors.kWhite),
                              ),
                              onPressed: () {
                                Navigator.of(context)
                                    .pop(); // Dismiss the dialog
                              },
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 10.0, horizontal: 20.0),
                                backgroundColor: Colors.redAccent,
                                // Button color
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                              ),
                              child: Text(
                                'Exit App',
                                style: FontSize.txt12_400
                                    .copyWith(color: AppColors.kWhite),
                              ),
                              onPressed: () async {
                                // AuthController cont = Get.find();
                                // final result = await cont.signOutWithAzureB2C();
                                // if (result.isSuccess) {
                                //   showCustomSnackBar(context: context, text: result.message);
                                //   await cont.deleteData();
                                //   context.go("/login");
                                //   Get.deleteAll();
                                // } else {
                                //   showCustomSnackBar(context: context, text: result.message);
                                // }
                                SystemNavigator.pop(); // Exit the app
                              },
                            ),
                          ],
                        );
                      },
                    );
                  }
                },
                text: isVerified ? 'Continue' : 'Go Home',
                vertical: 15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                      colors: AppColors.kDashboardGradient,
                      stops: [0, 1],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                ),
                textColor: AppColors.kWhite,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

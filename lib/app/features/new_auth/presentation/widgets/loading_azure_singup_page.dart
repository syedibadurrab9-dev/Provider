import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/controller/new_auth_controller.dart';

class LoadingAzureSingupPage extends StatelessWidget {
  LoadingAzureSingupPage({super.key, required this.newAuthController});
  final NewAuthController newAuthController;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Center(
        child: Container(
          // height: MediaQuery.of(context).size.height * 0.7,
          width: MediaQuery.of(context).size.width * 0.95,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 40,
                ),
                SizedBox(
                  height: 25,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          newAuthController.isAzureLoginPageLoaded.value
                              ? 'Connecting to '
                              : 'Getting things ready',
                          style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Montserrat',
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (newAuthController.isAzureLoginPageLoaded.value)
                        SizedBox(
                          width: 5,
                        ),
                      if (newAuthController.isAzureLoginPageLoaded.value)
                        Image.asset(
                          'assets/icons/azure.png',
                          fit: BoxFit.fitHeight,
                        ),
                    ],
                  ),
                ),
                if (!newAuthController.isAzureLoginPageLoaded.value)
                  SizedBox(
                    height: 10,
                  ),
                if (!newAuthController.isAzureLoginPageLoaded.value)
                  Flexible(
                    child: Text(
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      'ℹ️ This may take a moment',
                      style: TextStyle(
                          fontSize: 15,
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                SizedBox(
                  height: 20,
                ),
                CircularProgressIndicator(
                  color: AppColors.kBlue,
                  strokeCap: StrokeCap.round,
                  strokeAlign: -3,
                ),
                SizedBox(
                  height: 40,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

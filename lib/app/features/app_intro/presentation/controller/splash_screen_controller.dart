import 'dart:io';

import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:jothidam/app/features/app_intro/presentation/widgets/no_internet_dialog.dart';

class SplashScreenController extends GetxController {
  RxBool isInternetAvailable = false.obs;
  RxString statusText = ''.obs;
  RxBool showLoaderWidget = false.obs;

  Future<bool> checkInternetConnectivity(Function getData) async {
    try {
      final response = await get(Uri.parse('https://www.opendns.com'))
          .timeout(const Duration(seconds: 7));
      if (response.statusCode == 200) {
        isInternetAvailable.value = true;
        statusText.value = 'Initializing...';
        getData();

        return true;
      } else {
        isInternetAvailable.value = false;
        Get.dialog(
          barrierDismissible: false,
          NoInternetDialog(getData: getData),
        );

        return false;
      }
    } on SocketException {
      isInternetAvailable.value = false;
      Get.dialog(
        barrierDismissible: false,
        NoInternetDialog(getData: getData),
      );

      return false;
    } catch (e) {
      isInternetAvailable.value = false;
      Get.dialog(
        barrierDismissible: false,
        NoInternetDialog(getData: getData),
      );
      return false;
    }
  }
}

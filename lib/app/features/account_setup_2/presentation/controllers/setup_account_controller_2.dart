import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:image_picker/image_picker.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:jothidam/app/features/account_setup_2/presentation/screens/terms_and_condition.dart';
import 'package:jothidam/app/config/cache/auth/presentation/controllers/auth_controller.dart';

import '../../../../core/helpers/api/api_checker.dart';
import '../../../../core/helpers/response/response_model.dart';
import '../../../../config/cache/account_setup_1/data/model/user_model.dart';
import '../../../../config/cache/account_setup_1/data/repo/account_setup_repo.dart';

class AccountSetupProviderController2 extends GetxController {
  final TextEditingController txtBankNameCont = TextEditingController();
  final TextEditingController txtBankCardNumberCont = TextEditingController();
  final TextEditingController txtBankExpiryDateCont = TextEditingController();
  final TextEditingController txtCvcCont = TextEditingController();
  final TextEditingController txtChargesCont =
      TextEditingController(text: "5000");
  final TextEditingController txtPercentage =
      TextEditingController(text: '₹${(5000 / 60).toStringAsFixed(1)}/min');
  var currentFormIndex = 0;
  var localIndex = 0;
  RxBool isChecked = false.obs;

  final FocusNode bankNameFocus = FocusNode();
  final FocusNode bankCardNumberFocus = FocusNode();
  final FocusNode bankExpiryDateFocus = FocusNode();
  final FocusNode cvcFocus = FocusNode();
  final FocusNode chargeFocus = FocusNode();
  final FocusNode percentageFocus = FocusNode();
  UserModel userModel = UserModel();
  final AccountSetupRepo _accountSetupRepo = Get.find();
  final PageController pageController = PageController();
  bool isLoading = false, isPageInitialized = false;
  int selectedCharge = 5000;
  XFile? imageFile;
  AuthController authController = Get.find();

  // Getters
  double get progress => (currentFormIndex + 4) / 4;

  void getUserData() async {
    await authController.getDataUser();
    userModel = await _accountSetupRepo.readUserData();
    log('Token : ${GetStorage().read('TokenData')}');
    update(['pickImage']);
  }

  Future<ResponseModel> addAccountDetail(
      BuildContext context, UserModel userModel) async {
    try {
      isLoading = true;
      update(['terms&condition']);
      update(['saveAccountSetup']);
      userModel.isActive = true;
      await _accountSetupRepo.saveUserData(userModel);

      final response = await _accountSetupRepo.reAddAccountDetail(userModel);
      ResponseModel responseModel;
      if (response.statusCode >= 200 && response.statusCode <= 300) {
        responseModel = ResponseModel(true, response.body.toString());
      } else {
        // ApiChecker.checkApi(response);
        responseModel = ResponseModel(false, response.body.toString());
      }
      isLoading = false;
      update(['terms&condition']);
      update(['saveAccountSetup']);

      return responseModel;
    } catch (e) {
      isLoading = false;
      update(['saveAccountSetup']);
      update(['terms&condition']);
      log('error updating account details : $e');
      return ResponseModel(false, "Un-expected error occurred");
    }
  }

  Future<ResponseModel> uploadFilesAndHandleResponse(
      BuildContext context,
      String containerName,
      List<String> filePaths, // We accept file paths here
      Map<String, String> formData) async {
    try {
      // Start loading indicator
      isLoading = true;
      update([
        'fileUpload'
      ]); // Update the UI component responsible for file upload

      // Call the uploadFile function
      Response? response = await _accountSetupRepo.uploadFile(
          containerName, filePaths, formData);

      ResponseModel responseModel;

      // Handle the response
      if (response!.statusCode! >= 200 && response.statusCode! <= 300) {
        // If the response status is successful, return success
        responseModel = ResponseModel(true, response.body.toString());
      } else {
        // If the response status is an error, call the API checker and handle the error
        ApiChecker.checkApi(response);
        responseModel = ResponseModel(false, response.body["title"].toString());
      }

      // Stop loading indicator
      isLoading = false;
      update([
        'fileUpload'
      ]); // Update the UI component responsible for file upload

      return responseModel;
    } catch (e) {
      // Get.closeCurrentSnackbar().then((value) {
      //   Snack.show(
      //     title: 'Error',
      //     message: 'Technical info : ${e.toString()}',
      //     persistant: false,
      //     bgColor: Colors.red,
      //     snackPosition: SnackPosition.TOP,
      //     duration: const Duration(seconds: 15),
      //   );
      // });
      // In case of an exception, handle the error and stop loading indicator
      isLoading = false;
      update([
        'fileUpload'
      ]); // Update the UI component responsible for file upload
      return ResponseModel(false, "Unexpected error occurred: $e");
    }
  }

  Future<ResponseModel> updateAndSubmitUserAccount(BuildContext context) async {
    try {
      UserModel userModelCopy = UserModel.fromJson(userModel.toJson());
      // Start loading indicator
      isLoading = true;
      update(['terms&condition']);
      update(['saveAccountSetup']);

      // Step 1: Prepare formData if needed (optional based on your uploadFile API)
      Map<String, String> formData = {
        'user_id': userModelCopy.id ?? '',
        // Any other form data needed for the file upload process
      };
      // debug(userModelCopy.profilePictureUrl);
      // Step 2: Handle profile picture upload if the file path exists
      if (userModelCopy.profilePictureUrl != null &&
          userModelCopy.profilePictureUrl!.isNotEmpty &&
          File(userModelCopy.profilePictureUrl.toString()).existsSync()) {
        List<String> profilePicturePath = [userModelCopy.profilePictureUrl!];
        ResponseModel profilePictureResponse =
            await uploadFilesAndHandleResponse(
          context,
          'profilepicture',
          profilePicturePath,
          formData,
        );

        if (profilePictureResponse.isSuccess) {
          // Update profile picture URL in user model

          userModelCopy.profilePictureUrl = profilePictureResponse
              .message; // Assuming message contains the URL //! Updated this line to see if user profile picture error is solved or not
        } else {
          Get.closeCurrentSnackbar().then((value) {
            Snack.show(
              title: 'Error',
              message: 'Failed to upload Profile picture',
              persistant: false,
              bgColor: Colors.red,
              snackPosition: SnackPosition.TOP,
              duration: const Duration(seconds: 15),
            );
          });
          return ResponseModel(false, "Failed to upload profile picture.");
        }
      }
      // Step 6: Call addAccountDetail with the updated UserModel
      ResponseModel accountResponse =
          await addAccountDetail(context, userModelCopy);
      if (accountResponse.isSuccess) {
        return ResponseModel(true, "Account details added successfully.");
      } else {
        return ResponseModel(false,
            "Failed to update account details: ${accountResponse.message}");
      }
    } catch (e) {
      return ResponseModel(false, "Unexpected error occurred: $e");
    } finally {
      // Stop loading indicator
      isLoading = false;
      update(['terms&condition']);
      update(['saveAccountSetup']);
    }
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      imageFile = image;
      update(['pickImage2']);
    }
  }

  void updateSelectedCharge(int charge) {
    selectedCharge = charge;
    txtChargesCont.text = '$charge';
    update(['chargeButtons']); // Update the buttons section
  }

  Future<bool> _validateForm0(BuildContext context) async {
    if (userModel.profilePictureUrl == null ||
        userModel.profilePictureUrl == '') {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Profile picture is required',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 15),
        );
      });

      return false;
    }

    // Validate charges
    if (txtChargesCont.text.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Charges cannot be empty',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 15),
        );
      });

      return false;
    }

    int charges = int.tryParse(txtChargesCont.text) ?? 0;
    if (charges < 500 || charges > 10000) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Charges must be within limits',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 15),
        );
      });

      return false;
    }

    // Validate percentage
    if (txtPercentage.text.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Percentage cannot be empty',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 15),
        );
      });

      return false;
    }

    // int percentage = int.tryParse(txtPercentage.text.replaceAll('%', '')) ?? 0;
    // if (percentage < 50 || percentage > 75) {
    //   Get.closeCurrentSnackbar().then((value) {
    //     Snack.show(
    //       title: 'Error',
    //       message: 'Percentage must be in limits',
    //       persistant: false,
    //       bgColor: Colors.red,
    //       snackPosition: SnackPosition.TOP,
    //       duration: const Duration(seconds: 15),
    //     );
    //   });

    //   return false;
    // }

    // If all validations pass
    userModel.charges = txtChargesCont.text;
    // userModel.providerPercentage = txtPercentage.text;
    return true;
  }

  Future<bool> validateForm(BuildContext context) async {
    switch (currentFormIndex) {
      case 0:
        return _validateForm0(context);

      default:
        return false;
    }
  }

  void nextForm(BuildContext context) async {
    if (await validateForm(context)) {
      currentFormIndex++;

      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );

      update(['progress']);
      // debug(userModel);
      Get.to(() => const TermsAndConditions());
    }
  }

  // Navigate to the previous form page
  void backForm() {
    if (currentFormIndex > 0) {
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      currentFormIndex--;
    }
  }
}

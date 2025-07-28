import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jothidam/controllers/auth_controller.dart';
import 'package:jothidam/data/respository/auth_repo.dart';
import 'package:jothidam/utilities/AppConstants.dart';

import '../data/api/api_checker.dart';
import '../data/model/user_model.dart';
import '../data/model/response/response_model.dart';
import '../data/respository/account_setup_repo.dart';
import '../utilities/customWidgets/customSnackbar.dart';
import '../utilities/debug.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class AccountSetupProviderController2 extends GetxController {
  final TextEditingController txtBankNameCont = TextEditingController();
  final TextEditingController txtBankCardNumberCont = TextEditingController();
  final TextEditingController txtBankExpiryDateCont = TextEditingController();
  final TextEditingController txtCvcCont = TextEditingController();
  final TextEditingController txtChargesCont = TextEditingController(text: "5000");
  final TextEditingController txtPercentage = TextEditingController(text: '70%');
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
  @override
  void onInit() {
    super.onInit();
  }

  void getUserData() async {
    await authController.getDataUser();
    userModel = await _accountSetupRepo.readUserData();
    update(['pickImage']);
  }

  Future<ResponseModel> addAccountDetail(BuildContext context, UserModel userModel) async {
    try {
      isLoading = true;
      update(['terms&condition']);
      update(['saveAccountSetup']);
      userModel.isActive = true;
      await _accountSetupRepo.saveUserData(userModel);
      Response response = await _accountSetupRepo.reAddAccountDetail(userModel);
      ResponseModel responseModel;
      if (response.statusCode! >= 200 && response.statusCode! <= 300) {
        responseModel = ResponseModel(true, response.body.toString());
      } else {
        ApiChecker.checkApi(response, context);
        responseModel = ResponseModel(false, response.body["title"].toString());
      }
      isLoading = false;
      update(['terms&condition']);
      update(['saveAccountSetup']);

      return responseModel;
    } catch (e) {
      isLoading = false;
      update(['saveAccountSetup']);
      update(['terms&condition']);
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
      update(['fileUpload']); // Update the UI component responsible for file upload

      // Call the uploadFile function
      Response response = await _accountSetupRepo.uploadFile(containerName, filePaths, formData);

      ResponseModel responseModel;

      // Handle the response
      if (response.statusCode! >= 200 && response.statusCode! <= 300) {
        // If the response status is successful, return success
        responseModel = ResponseModel(true, response.body.toString());
      } else {
        // If the response status is an error, call the API checker and handle the error
        ApiChecker.checkApi(response, context);
        responseModel = ResponseModel(false, response.body["title"].toString());
      }

      // Stop loading indicator
      isLoading = false;
      update(['fileUpload']); // Update the UI component responsible for file upload

      return responseModel;
    } catch (e) {
      // In case of an exception, handle the error and stop loading indicator
      isLoading = false;
      update(['fileUpload']); // Update the UI component responsible for file upload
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
      debug(userModelCopy.profilePictureUrl);
      // Step 2: Handle profile picture upload if the file path exists
      if (userModelCopy.profilePictureUrl != null &&
          userModelCopy.profilePictureUrl!.isNotEmpty &&
          File(userModelCopy.profilePictureUrl.toString()).existsSync()) {
        List<String> profilePicturePath = [userModelCopy.profilePictureUrl!];
        ResponseModel profilePictureResponse = await uploadFilesAndHandleResponse(
          context,
          'profilepicture',
          profilePicturePath,
          formData,
        );

        if (profilePictureResponse.isSuccess) {
          // Update profile picture URL in user model
          userModelCopy.profilePictureUrl =
              profilePictureResponse.message; // Assuming message contains the URL
        } else {
          return ResponseModel(false, "Failed to upload profile picture.");
        }
      }
      // Step 6: Call addAccountDetail with the updated UserModel
      ResponseModel accountResponse = await addAccountDetail(context, userModelCopy);
      if (accountResponse.isSuccess) {
        return ResponseModel(true, "Account details updated successfully.");
      } else {
        return ResponseModel(false, "Failed to update account details: ${accountResponse.message}");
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
    if (userModel.profilePictureUrl == null || userModel.profilePictureUrl == '') {
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.profilePictureCanNotBeEmpty,
      );
      return false;
    }

    // Validate charges
    if (txtChargesCont.text.isEmpty) {
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.chargesCanNotEmpty,
      );
      return false;
    }

    int charges = int.tryParse(txtChargesCont.text) ?? 0;
    if (charges < 500 || charges > 10000) {
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.chargesMustBeWithinLimits,
      );
      return false;
    }

    // Validate percentage
    if (txtPercentage.text.isEmpty) {
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.percentageCanNotEmpty,
      );
      return false;
    }

    int percentage = int.tryParse(txtPercentage.text.replaceAll('%', '')) ?? 0;
    if (percentage < 50 || percentage > 75) {
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.percentageMustBeWithinLimits,
      );
      return false;
    }

    // If all validations pass
    userModel.charges = txtChargesCont.text;
    userModel.providerPercentage = txtPercentage.text;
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
      debug(userModel);
      context.push(RouteConstant.termsAndConditions);
    }
  }

  // Navigate to the previous form page
  void backForm() {
    if (currentFormIndex > 0) {
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }
}

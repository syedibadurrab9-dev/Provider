import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/model/skills.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/model/user_model.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/repo/account_setup_repo.dart';
import 'package:jothidam/app/features/account_setup_2/presentation/screens/pending_verification.dart';
import 'package:jothidam/app/features/account_setup_2/presentation/screens/verification_success.dart';
import 'package:jothidam/app/config/cache/auth/data/repo/auth_repo.dart';
import 'package:jothidam/app/features/manage_avalibility/data/model/availability.dart';

import '../../../../../core/helpers/api/api_checker.dart';
import '../../../../../core/helpers/response/response_model.dart';

class AccountSetupProviderController extends GetxController {
  // Properties
  PhoneNumber initialNumber = PhoneNumber(isoCode: 'IN');

  var selectedIdentification = '';
  var filesIdentification = <PlatformFile>[].obs;
  var fileAwards = <PlatformFile>[].obs;
  var filesCertificate = <PlatformFile>[].obs;
  File? currentFile; // Current file selected
  List<Award> awards = [];
  List<Certificate> certificates = [];
  List<ProviderIdentificationFile> providerIdentificationFiles = [];
  String? selectedCountry;
  List<String> countryList = [
    'India',
    'Sri lanka',
  ];

  final List<LanguagesKnown> languagesKnown = [
    LanguagesKnown(knownLanguage: 'English'),
    LanguagesKnown(knownLanguage: 'Tamil'),
    LanguagesKnown(knownLanguage: 'Telugu'),
    LanguagesKnown(knownLanguage: 'Kannada'),
    LanguagesKnown(knownLanguage: 'Malayalam'),
  ];
  bool isGradientColorRed = false;
  List<LanguagesKnown> selectedLanguagesKnown = [];
  List<RxBool> selectedLanguages = List.generate(5, (index) => false.obs);
  var experienceYears = 0;
  bool isLoading = false, isPageInitialized = false;
  var experienceMonths = 0;
  var selectedDayOption = 0.obs;
  final AccountSetupRepo _accountSetupRepo = Get.find();
  late List<Skills> skills;

  List<String> selectedSkills = [];
  RxBool isChecked = false.obs;
  RxBool isTrue = true.obs;
  final TextEditingController txtNameCont = TextEditingController();
  final TextEditingController txtDobCont = TextEditingController();
  final TextEditingController txtShortBiographyCont = TextEditingController();
  final TextEditingController txtAddressCont = TextEditingController();
  final TextEditingController txtPhoneCont = TextEditingController();
  final TextEditingController qualificationController = TextEditingController();
  final TextEditingController youtubeController = TextEditingController();
  final TextEditingController awardNameController = TextEditingController();
  final TextEditingController awardDateController = TextEditingController();
  final TextEditingController certificateNameController =
      TextEditingController();
  final TextEditingController certificateDateController =
      TextEditingController();
  final FocusNode nameFocus = FocusNode();
  final FocusNode phoneFocus = FocusNode();
  final FocusNode yearDropFocus = FocusNode();
  final FocusNode monthDropFocus = FocusNode();
  final FocusNode dateOfBirthFocus = FocusNode();
  final FocusNode shortBiographyFocus = FocusNode();
  final FocusNode addressFocus = FocusNode();
  RxString countryCode = "+91".obs;
  var currentFormIndex = 0;
  var localIndex = 0;
  var isTamilSelected = false.obs;
  var isEnglishSelected = false.obs;
  var isVoiceSelected = false.obs;
  var isVideoSelected = false.obs;
  final PageController pageController = PageController();
  XFile? imageFile;
  bool isAwardSection = false;
  bool isCertificateSection = false;
  bool isAwardBtnDisabled = true;
  bool isCertificateBtnDisabled = true;

  // Getters
  double get progress => (currentFormIndex) / 7;

  // User Model
  UserModel userModel = UserModel();

  @override
  void onInit() async {
    // initializeData();
    skills = await Get.find<AccountSetupRepo>().getProviderSkills();
    super.onInit();
  }

  void updateSelectedSkill(int index) {
    List<Skills> tempSkills = skills;
    tempSkills[index].isSelected = !tempSkills[index].isSelected;
    skills = tempSkills;
    update(['skillsSheet']);
  }

  void addIdentificationFiles(List<PlatformFile> newFiles) {
    if (filesIdentification.length + newFiles.length <= 3) {
      // Add new files to RxList<PlatformFile>
      filesIdentification.addAll(newFiles);

      // Convert and add the new files to providerIdentificationFiles
      List<ProviderIdentificationFile> newProviderFiles = newFiles.map((file) {
        return ProviderIdentificationFile(
            fileUrl: file.path); // Assuming file.path is what you need
      }).toList();

      providerIdentificationFiles
          .addAll(newProviderFiles); // Add to providerIdentificationFiles list

      update();
    }
  }

  void removeIdentificationFile(PlatformFile file) {
    // Remove file from RxList<PlatformFile>
    filesIdentification.remove(file);

    // Remove corresponding ProviderIdentificationFile by matching fileUrl
    providerIdentificationFiles
        .removeWhere((providerFile) => providerFile.fileUrl == file.path);

    update();
  }

  void addAwardsFiles(List<PlatformFile> newFiles) {
    if (fileAwards.length + newFiles.length <= 3) {
      fileAwards.addAll(newFiles);
      update();
    }
  }

  void removeAwardsFile(PlatformFile file) {
    if (fileAwards.isNotEmpty) fileAwards.remove(file);
    update();
  }

  void addCertificateFiles(List<PlatformFile> newFiles) {
    if (filesCertificate.length + newFiles.length <= 3) {
      filesCertificate.addAll(newFiles);
      update();
    }
  }

  void removeCertificateFile(PlatformFile file) {
    if (filesCertificate.isNotEmpty) filesCertificate.remove(file);
    update();
  }

  void addAwardTemporarily(BuildContext context) {
    if (awardNameController.text.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Award name is required',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return;
    }

    if (awardDateController.text.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Award date is required',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return;
    }

    // if (fileAwards.isEmpty) {
    //   Get.closeCurrentSnackbar().then((value) {
    //     Snack.show(
    //       title: 'Error',
    //       message: 'Please upload atleast one file',
    //       persistant: false,
    //       bgColor: Colors.red,
    //       snackPosition: SnackPosition.TOP,
    //     );
    //   });

    //   return;
    // }

    // Convert PlatformFile to AwardFile before adding the award
    List<AwardFile> awardFiles = [];
    if (fileAwards.isNotEmpty) {
      awardFiles = fileAwards.map((platformFile) {
        return AwardFile(
          fileUrl: platformFile.path,
        );
      }).toList();
    }

    try {
      // Parse the award date text into a DateTime object
      DateTime awardDate =
          DateFormat('dd/MM/yyyy').parse(awardDateController.text);

      // Create a new Award object
      Award newAward = Award(
        awardName: awardNameController.text,
        awardDate: awardDate,
        awardFiles: awardFiles,
      );

      // Add the award to the awards list
      awards.add(newAward);

      // Clear the form fields for the next award
      awardNameController.clear();
      awardDateController.clear();
      if (fileAwards.isNotEmpty) fileAwards.clear();
      // Update the state/UI
      update(['awardsFile']); // Notify listeners about changes
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Success',
          message: 'Awards added successfully.',
          persistant: false,
          bgColor: Colors.green,
          snackPosition: SnackPosition.TOP,
        );
      });
    } catch (e) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Invalid date format. Please use DD/MM/YYYY.',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });
    }
  }

  Future<ResponseModel> uploadFilesAndHandleResponse(
      BuildContext context,
      String containerName,
      List<String> filePaths,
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
        // Extract the file URL from the response body

        String fileUrl = response.body; // Assuming resultData contains the URL

        responseModel =
            ResponseModel(true, fileUrl); // Return only the file URL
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
      //TODO: show error if needed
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
      UserModel userModelCopy = userModel;

      try {
        userModelCopy.id = StorageController().getStoredId();
      } catch (e) {
        //TODO: show error if needed
      }

      log('UserModel copy : ${jsonEncode(userModelCopy)}');
      // Start loading indicator
      isLoading = true;
      update(['terms&condition']);
      update(['saveAccountSetup']);

      // Step 1: Prepare formData if needed (optional based on your uploadFile API)
      Map<String, String> formData = {
        // 'roleType': 'Provider',
        // 'email': await _authRepo.readEmail(),
        // Any other form data needed for the file upload process
      };

      // Step 2: Handle profile picture upload if the file path exists

      if (userModelCopy.profilePictureUrl != null &&
          userModelCopy.profilePictureUrl!.isNotEmpty) {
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
          userModelCopy.profilePictureUrl = profilePictureResponse.message;
        } else {
          return ResponseModel(false, "Failed to upload profile picture.");
        }
      }

      // Step 3: Handle identification files upload

      if (userModelCopy.providerIdentificationFiles != null &&
          userModelCopy.providerIdentificationFiles!.isNotEmpty) {
        List<String> identificationFilePaths = userModelCopy
            .providerIdentificationFiles!
            .map((file) => file.fileUrl!)
            .toList();
        ResponseModel? identificationResponse;
        try {
          identificationResponse = await uploadFilesAndHandleResponse(
            context,
            'identifications',
            identificationFilePaths,
            formData,
          );
          if (identificationResponse.isSuccess) {
            // Update identification file URLs in user model
            userModelCopy.providerIdentificationFiles!.clear();
            userModelCopy.providerIdentificationFiles = identificationFilePaths
                .map((filePath) => ProviderIdentificationFile(
                    fileUrl: identificationResponse!.message))
                .toList();
          } else {
            return ResponseModel(
                false, "Failed to upload identification files.");
          }
        } catch (e) {
          //TODO: show error if needed
        }
      }

      // Step 4: Handle certificate file uploads

      if (userModelCopy.certificates != null &&
          userModelCopy.certificates!.isNotEmpty) {
        for (var certificate in userModelCopy.certificates!) {
          List<String> certificateFilePaths = certificate.certificateFiles!
              .map((file) => file.fileUrl!)
              .toList();

          ResponseModel certificateResponse =
              await uploadFilesAndHandleResponse(
            context,
            'certificates',
            certificateFilePaths,
            formData,
          );

          if (certificateResponse.isSuccess) {
            certificate.certificateFiles!.clear();
            certificate.certificateFiles = certificateFilePaths
                .map((filePath) =>
                    CertificateFile(fileUrl: certificateResponse.message))
                .toList();
          } else {
            return ResponseModel(false, "Failed to upload certificate files.");
          }
        }
      }

      // Step 5: Handle awards file uploads

      if (userModelCopy.awards != null && userModelCopy.awards!.isNotEmpty) {
        for (var award in userModelCopy.awards!) {
          List<String> awardFilePaths =
              award.awardFiles!.map((file) => file.fileUrl!).toList();

          ResponseModel awardResponse = await uploadFilesAndHandleResponse(
            context,
            'awards',
            awardFilePaths,
            formData,
          );

          if (awardResponse.isSuccess) {
            award.awardFiles!.clear();
            award.awardFiles = awardFilePaths
                .map((filePath) => AwardFile(fileUrl: awardResponse.message))
                .toList();
          } else {
            return ResponseModel(false, "Failed to upload award files.");
          }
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
      //TODO: show error if needed

      return ResponseModel(false, "Unexpected error occurred: $e");
    } finally {
      // Stop loading indicator
      isLoading = false;
      update(['terms&condition']);
      update(['saveAccountSetup']);
    }
  }

  Future<ResponseModel> addAccountDetail(
      BuildContext context, UserModel userModelIn) async {
    try {
      isLoading = true;
      update(['terms&condition']);
      update(['saveAccountSetup']);

      final response = await _accountSetupRepo.addAccountDetail(userModelIn);
      ResponseModel responseModel;
      if (response.statusCode! >= 200 && response.statusCode! <= 300) {
        responseModel = ResponseModel(true, response.body.toString());
      } else {
        ApiChecker.checkApi(response);
        responseModel = ResponseModel(false, response.body["title"].toString());
      }
      isLoading = false;
      update(['terms&condition']);
      update(['saveAccountSetup']);

      return responseModel;
    } catch (e) {
      //TODO: show error if needed
      isLoading = false;
      update(['saveAccountSetup']);
      update(['terms&condition']);
      return ResponseModel(false, "Un-expected error occurred");
    }
  }

  // Availability list for days of the week
  List<Availability> availabilityList = [
    Availability(dayOfWeek: 'Sun'),
    Availability(dayOfWeek: 'Mon'),
    Availability(dayOfWeek: 'Tue'),
    Availability(dayOfWeek: 'Wed'),
    Availability(dayOfWeek: 'Thu'),
    Availability(dayOfWeek: 'Fri'),
    Availability(dayOfWeek: 'Sat'),
  ].obs;

  // Toggle availability for a specific day
  void toggleDayAvailability(String day) {
    int index =
        availabilityList.indexWhere((element) => element.dayOfWeek == day);

    if (index != -1) {
      var availability = availabilityList[index];
      availability.isAvailable = !availability.isAvailable;

      if (!availability.isAvailable) {
        availability.timeSlots.clear();
      }
      availabilityList[index] = availability;
      update([
        'AvailabilityDayCard',
      ]);
    }
  }

  // Validate time slots for a specific day
  bool isTimeSlotValid(String day, TimeOfDay start, TimeOfDay end) {
    int index =
        availabilityList.indexWhere((element) => element.dayOfWeek == day);
    if (index != -1) {
      var availability = availabilityList[index];
      if (start.hour + 1 != end.hour || start.minute != end.minute) {
        return false;
      }
      if (end.hour < start.hour ||
          (end.hour == start.hour && end.minute <= start.minute)) {
        return false;
      }
      for (var slot in availability.timeSlots) {
        if ((start.hour < int.parse(slot.endHour) ||
                (start.hour == int.parse(slot.endHour) &&
                    start.minute < int.parse(slot.endMinute))) &&
            (end.hour > int.parse(slot.startHour) ||
                (end.hour == int.parse(slot.startHour) &&
                    end.minute > int.parse(slot.startMinute)))) {
          return false;
        }
      }
    }
    return true;
  }

// Add a new time slot to a specific day
  void addTimeSlot(String day, TimeOfDay start, TimeOfDay end) {
    int index =
        availabilityList.indexWhere((element) => element.dayOfWeek == day);
    if (index != -1 && isTimeSlotValid(day, start, end)) {
      var availability = availabilityList[index];
      var updatedSlots = List<TimeSlot>.from(availability.timeSlots);
      // Function to format time strings
      String formatTime(String time) {
        if (time.length == 1) {
          time = '0$time';
        }
        return time;
      }

      updatedSlots.add(TimeSlot(
        startHour: formatTime(start.hour.toString()),
        startMinute: formatTime(start.minute.toString()),
        endHour: formatTime(end.hour.toString()),
        endMinute: formatTime(end.minute.toString()),
      ));
      availability.timeSlots = updatedSlots;
      availabilityList[index] = availability;
      update(['AvailabilityDayCard']);
    }
  }

// Remove a time slot from a specific day
  void removeTimeSlot(String day, int index) {
    int dayIndex =
        availabilityList.indexWhere((element) => element.dayOfWeek == day);
    if (dayIndex != -1) {
      var availability = availabilityList[dayIndex];
      var updatedSlots = List<TimeSlot>.from(availability.timeSlots);
      updatedSlots.removeAt(index);
      availability.timeSlots = updatedSlots;
      if (updatedSlots.isEmpty) {
        availability.isAvailable = false;
      }
      availabilityList[dayIndex] = availability;

      update(['AvailabilityDayCard']);
    }
  }

  void removeAward(int index) {
    if (index >= 0 && index < awards.length) {
      awards.removeAt(index);
      update(['awardsFile']); // Notify listeners about changes
    } else {
      // Optionally handle the case where the index is out of range
      Get.snackbar(
          "Error", "Attempted to delete.svg an award that doesn't exist.");
    }
  }

  void addCertificateTemporarily(BuildContext context) {
    if (certificateNameController.text.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Certificate name is required',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return;
    }

    if (certificateDateController.text.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Certificate date is required',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return;
    }

    // if (filesCertificate.isEmpty) {
    //   Get.closeCurrentSnackbar().then((value) {
    //     Snack.show(
    //       title: 'Error',
    //       message: 'Please upload atleast one file',
    //       persistant: false,
    //       bgColor: Colors.red,
    //       snackPosition: SnackPosition.TOP,
    //     );
    //   });

    //   return;
    // }

    // Convert PlatformFile to CertificateFile
    List<CertificateFile> certificateFiles = [];
    if (filesCertificate.isNotEmpty) {
      certificateFiles = filesCertificate.map((platformFile) {
        return CertificateFile(
          fileUrl: platformFile.path,
        );
      }).toList();
    }

    // Parse the certificate date into a DateTime object
    try {
      DateTime? certificateDate =
          DateFormat('dd/MM/yyyy').parseStrict(certificateDateController.text);

      // Create a new Certificate object
      Certificate newCertificate = Certificate(
        certificateName: certificateNameController.text,
        certificateDate: certificateDate,
        certificateFiles: certificateFiles,
      );

      // Add the certificate to the list
      certificates.add(newCertificate);

      // Clear the form fields
      certificateNameController.clear();
      certificateDateController.clear();
      if (filesCertificate.isNotEmpty) filesCertificate.clear();

      // Update the state/UI
      update(['certificateFile']);
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Success',
          message: 'Certificate added successfully.',
          persistant: false,
          bgColor: Colors.green,
          snackPosition: SnackPosition.TOP,
        );
      });
    } catch (e) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Invalid certificate date format',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });
    }
  }

  void removeCertificate(
    int index,
  ) {
    if (index >= 0 && index < certificates.length) {
      certificates.removeAt(index);
      update(['certificateFile']);
      // Notify listeners about changes
    } else {
      // Optionally handle the case where the index is out of range
    }
  }

  // Setters for various properties
  void setIdentification(String value) {
    selectedIdentification = value;
    update(['customRadioButton']);
  }

  void setDateOfBirth(String value) {
    txtDobCont.text = value;
    update(['buildDateOfBirthField']);
  }

  void setExperienceYears(int value) {
    experienceYears = value;
    update(['buildExperienceFields']);
  }

  void setExperienceMonths(int value) {
    experienceMonths = value;
    update(['buildExperienceFields']);
  }

  void toggleTamil() {
    isTamilSelected.value = !isTamilSelected.value;
  }

  void toggleEnglish() {
    isEnglishSelected.value = !isEnglishSelected.value;
  }

  void toggleVoice() {
    isVoiceSelected.value = !isVoiceSelected.value;
  }

  void toggleVideo() {
    isVideoSelected.value = !isVideoSelected.value;
  }

  bool validateAwards() {
    return awards.isNotEmpty &&
        awards.every((award) => award.awardName!.isNotEmpty);
  }

  // Form Validation
  Future<bool> _validateForm0(BuildContext context) async {
    if (txtNameCont.text.trim().isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Name cannot be empty',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    if (txtNameCont.text.trim().length < 3) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Name is too short',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    if (txtNameCont.text.trim().length > 25) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Name too long',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    if (txtPhoneCont.text.trim().isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Phone number cannot be empty',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    if (txtPhoneCont.text.trim().length < 9 ||
        txtPhoneCont.text.trim().length > 13) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message:
              'Phone number is not valid, please enter a valid phone number',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    if (selectedCountry == null) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Please select your country',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    if (!isTamilSelected.value && !isEnglishSelected.value) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Select at least one language',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    if (!isVoiceSelected.value && !isVideoSelected.value) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Select atleast one service',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    AuthRepo authRepo = Get.find();
    userModel.name = txtNameCont.text.trim();
    userModel.mobileNumber = txtPhoneCont.text.trim();
    userModel.email = await authRepo.readEmail();
    userModel.countryCode = countryCode.value;
    userModel.country = selectedCountry!;
    userModel.languages = [
      if (isTamilSelected.value) Language(language: 'Tamil'),
      if (isEnglishSelected.value) Language(language: 'English'),
    ];
    userModel.serviceTypes = [
      if (isVoiceSelected.value) ServiceType(serviceType: 'Voice'),
      if (isVideoSelected.value) ServiceType(serviceType: 'Video'),
    ];

    return true;
  }

  Future<bool> _validateForm1(BuildContext context) async {
    if (txtDobCont.text.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Birth date is required',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }

    if (experienceYears < 0) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Experience cannot be empty',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    // Add validation to ensure that both experienceMonths and experienceYears are not zero
    if (experienceYears == 0) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Experience too short to proceed further',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    if (txtShortBiographyCont.text.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Please enter a short biography',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    if (txtShortBiographyCont.text.length < 100) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Biography too short, please provide more details',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    if (txtShortBiographyCont.text.length > 500) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Biography too long, please make it a bit brief',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    if (txtAddressCont.text.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Address cannot be empty',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    if (txtAddressCont.text.length < 15) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Address is too short, please provide the complete address',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    if (txtAddressCont.text.length > 70) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Address too long, please modify it and make it precise',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }

    userModel.dateOfBirth = DateTime.tryParse(txtDobCont.text);
    userModel.experienceYear = experienceYears.toString();
    userModel.experienceMonth = experienceMonths.toString();
    userModel.shortBiography = txtShortBiographyCont.text;
    userModel.address = txtAddressCont.text;

    return true;
  }

  Future<bool> _validateForm2(BuildContext context) async {
    if (selectedIdentification.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Identification cannot be empty',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }

    if (filesIdentification.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Upload id cannot be empty',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }

    // Save identification and files to user model
    userModel.identification = selectedIdentification;
    userModel.providerIdentificationFiles = providerIdentificationFiles;

    return true;
  }

  bool isLanguagesValid() {
    return selectedLanguagesKnown.isNotEmpty;
  }

  Future<bool> _validateForm3(BuildContext context) async {
    // Check if qualification is empty
    if (qualificationController.text.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Qualifications cannot be empty',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }

    // Check if no skill is selected
    for (int i = 0; i < skills.length; i++) {
      if (skills[i].isSelected) {
        selectedSkills.add(skills[i].name);
      }
    }
    if (selectedSkills.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Please select at least one skill',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });
      return false;
    }

    // Check if YouTube link is empty
    if (youtubeController.text.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Please enter a YouTube link',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }
    // Save valid data to the user model
    userModel.qualification = qualificationController.text;
    List<String> tempSkills = [];

    for (int i = 0; i < selectedSkills.length; i++) {
      tempSkills.add(selectedSkills[i]);
    }
    userModel.providerSkills = tempSkills;
    userModel.youtubeLink = youtubeController.text;

    return true;
  }

  Future<bool> _validateForm4(BuildContext context) async {
    if (!isLanguagesValid()) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Please select atleast one language',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
        );
      });

      return false;
    }

    if (selectedDayOption.value == 0) {
      bool hasSelectedDay =
          availabilityList.any((element) => element.isAvailable);
      if (!hasSelectedDay) {
        Get.closeCurrentSnackbar().then((value) {
          Snack.show(
            title: 'Error',
            message: 'Atleast one slot is needed',
            persistant: false,
            bgColor: Colors.red,
            snackPosition: SnackPosition.TOP,
          );
        });

        return false;
      }
    }

    userModel.knownLanguages = selectedLanguagesKnown;
    userModel.availabilities = availabilityList;
    return true;
  }

  //
  Future<bool> _validateForm5(BuildContext context) async {
    // Validate that at least one certificate image/file is uploaded

    // Assign data to the user model
    userModel.awards = awards;
    return true;
  }

  Future<bool> _validateForm6(BuildContext context) async {
    // Validate that at least one certificate image/file is uploaded

    // Assign data to the user model
    userModel.certificates = certificates;
    return true;
  }

  Future<bool> validateForm(BuildContext context) async {
    switch (currentFormIndex) {
      case 0:
        return _validateForm0(context);
      case 1:
        return _validateForm1(context);
      case 2:
        return _validateForm2(context);
      case 3:
        return _validateForm3(context);
      case 4:
        return _validateForm4(context);
      case 5:
        return _validateForm5(context);
      case 6:
        return _validateForm6(context);
      default:
        return false;
    }
  }

  void nextForm(BuildContext context) async {
    try {
      if (await validateForm(context)) {
        if (currentFormIndex == 6) {
          if (userModel.profilePictureUrl == null ||
              userModel.profilePictureUrl!.isEmpty) {
            isGradientColorRed = true;
            update(['progress']);
            Get.snackbar('No Profile Picture added',
                'Profile picture is necessary for verification, please add one before submitting form',
                colorText: Colors.white, backgroundColor: Colors.red);
            return;
          }
          isGradientColorRed = false;
          update(['progress']);
          log('User model : ${jsonEncode(userModel.toJson())}');

          await _accountSetupRepo.saveUserData(userModel);

          if (context.mounted) {
            ResponseModel response = await updateAndSubmitUserAccount(context);

// Check the result
            if (response.isSuccess) {
              Get.offAll(() => const PendingVerificationScreen(
                  title: 'You are almost there',
                  reason:
                      'We are reviewing your profile, please check back later.'));
            } else {}
          }
          return;
        }
        if (currentFormIndex < 6) {
          currentFormIndex++;

          await _accountSetupRepo.saveUserData(userModel);
          pageController.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeIn,
          );
          update([
            'progress',
          ]);
          if (currentFormIndex == 5) {
            isAwardSection = true;
            await Future.delayed(Duration(milliseconds: 1200));
            update(['saveAccountSetup']);
          }
          if (currentFormIndex == 6) {
            isAwardSection = false;
            isCertificateSection = true;
            await Future.delayed(Duration(milliseconds: 1200));
            update(['saveAccountSetup']);
          }
        }
      }
      // debug(userModel);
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
    }
  }

  // Navigate to the previous form page
  void backForm() async {
    log('page index previous : $currentFormIndex');
    if (currentFormIndex > 0) {
      if (currentFormIndex == 5) {
        isAwardSection = false;
      }
      if (currentFormIndex == 6) {
        isCertificateSection = false;
        isAwardSection = true;
      }

      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

      update(['progress', 'saveAccountSetup']);
      log('page index : $currentFormIndex');
    }
  }

  // Pick an image from the gallery
  // Future<void> pickImage() async {
  //   final ImagePicker picker = ImagePicker();
  //   final XFile? image = await picker.pickImage(source: ImageSource.gallery);
  //   if (image != null) {
  //     imageFile = image;
  //     update(['pickImage']);
  //   }
  // }

  // Set day option
  void setDayOption(int value) {
    selectedDayOption.value = value;
    update(['setDayOption']); // Refresh all UI components using this controller
  }

  @override
  void onClose() {
    // Dispose controllers and focus nodes
    txtNameCont.dispose();
    txtDobCont.dispose();
    txtShortBiographyCont.dispose();
    txtAddressCont.dispose();
    nameFocus.dispose();
    dateOfBirthFocus.dispose();
    shortBiographyFocus.dispose();
    addressFocus.dispose();
    super.onClose();
  }
}

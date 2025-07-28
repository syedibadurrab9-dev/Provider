import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:jothidam/app/config/AppConstants.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/model/skills.dart';
import 'package:jothidam/app/config/country_codes_map.dart';
import 'package:jothidam/app/core/controllers/jwt_controller.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:jothidam/app/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/model/user_model.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/repo/account_setup_repo.dart';
import 'package:jothidam/app/config/cache/auth/data/repo/auth_repo.dart';
import 'package:jothidam/app/features/manage_avalibility/data/model/availability.dart';

import '../../../../../core/helpers/api/api_checker.dart';
import '../../../../../core/helpers/response/response_model.dart';
import 'package:http/http.dart' as http;

class ProfileController extends GetxController {
  // Properties
  var selectedIdentification = '';

  bool isPhoneNumberValid = true;
  var filesIdentification = <PlatformFile>[].obs;
  var fileAwards = <PlatformFile>[].obs;
  var filesCertificate = <PlatformFile>[].obs;
  File? currentFile; // Current file selected
  List<Award> awards = [];
  List<Certificate> certificates = [];
  List<ProviderIdentificationFile> providerIdentificationFiles = [];
  Rx<String> countryCode = ''.obs;
  late List<Skills> skills;
  final List<LanguagesKnown> languagesKnown = [
    LanguagesKnown(knownLanguage: 'English'),
    LanguagesKnown(knownLanguage: 'Tamil'),
    LanguagesKnown(knownLanguage: 'Telugu'),
    LanguagesKnown(knownLanguage: 'Kannada'),
    LanguagesKnown(knownLanguage: 'Malayalam'),
  ];
  List<LanguagesKnown> selectedLanguagesKnown = [];
  List<RxBool> selectedLanguages = List.generate(5, (index) => false.obs);
  var experienceYears = 0;
  bool isLoading = false, isPageInitialized = false;
  var experienceMonths = 0;
  var selectedDayOption = 0.obs;
  final AccountSetupRepo _accountSetupRepo = Get.find();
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
  final TextEditingController txtChargesCont =
      TextEditingController(text: "5000");
  final TextEditingController txtPercentage =
      TextEditingController(text: '₹${(5000 / 60).toStringAsFixed(1)}/min');
  final FocusNode nameFocus = FocusNode();
  final FocusNode phoneFocus = FocusNode();
  final FocusNode yearDropFocus = FocusNode();
  final FocusNode monthDropFocus = FocusNode();
  final FocusNode dateOfBirthFocus = FocusNode();
  final FocusNode shortBiographyFocus = FocusNode();
  final FocusNode addressFocus = FocusNode();
  final FocusNode chargeFocus = FocusNode();
  final FocusNode percentageFocus = FocusNode();
  var currentFormIndex = 0;
  var localIndex = 0;
  var isTamilSelected = false.obs;
  var isEnglishSelected = false.obs;
  var isVoiceSelected = false.obs;
  var isVideoSelected = false.obs;
  String isoCode = '';
  final PageController pageController = PageController();
  DashboardController cont = Get.find();

  XFile? imageFile;
  int selectedCharge = 5000;

  // Getters
  double get progress => (currentFormIndex) / 7;

  // User Model
  UserModel userModel = UserModel();
  List<Skills> gotSkills = [];
  bool isAwardSection = false;
  bool isCertificateSection = false;
  bool isAwardBtnDisabled = true;
  bool isCertificateBtnDisabled = true;

  Future<List<Skills>> getProviderSkills() async {
    try {
      final response = await http.get(
          headers: await JWTController().headers(
              includeToken: true,
              isRoleProvider: true,
              includeApplicationTypeJson: true),
          Uri.parse('${ApiConstants.baseUrl}/Skill/GetAll'));
      log('Getting provider skills response : ${response.body}');
      List data = jsonDecode(response.body)['resultData'];
      List<Skills> skills = [];
      for (Map<String, dynamic> skill in data) {
        skills.add(Skills.fromJson(skill));
      }

      log('First skill name : ${skills.first.name}');
      gotSkills = skills;
      return skills;
    } catch (e) {
      debugPrint(e.toString());
      return [];
    }
  }

  void initializeData() async {
    // userModel = cont.userModel;
    userModel = Get.find<AccountSetupRepo>().getUserData() ?? cont.userModel;

    log('Got userModel : ${userModel.toJson()}');
    skills = await getProviderSkills();

    List tempSkills = userModel.providerSkills ?? [];
    for (int i = 0; i < tempSkills.length; i++) {
      if (tempSkills[i].toString() == skills[i].name) {
        skills[i].isSelected = true;
      }
    }

    // final regionInfo = await PhoneNumberUtil.

    // debug(userModel);

    // Populate the form fields with values from userModel
    countryCode.value = userModel.countryCode ?? '';
    isoCode = CountryCodesMap.codes[countryCode.value] ?? '+91';

    txtNameCont.text = userModel.name ?? '';
    txtPhoneCont.text = userModel.mobileNumber ?? '';
    txtDobCont.text = DateFormat('dd/MM/yyyy').format(userModel.dateOfBirth ??
        DateTime.now().subtract(const Duration(days: 6000)));
    txtShortBiographyCont.text = userModel.shortBiography ?? '';
    txtAddressCont.text = userModel.address ?? '';
    qualificationController.text = userModel.qualification ?? '';
    txtChargesCont.text = userModel.charges ?? '5000';
    txtPercentage.text =
        '₹${(int.parse(userModel.charges ?? '5000') / 60).toStringAsFixed(1)}/min';
    youtubeController.text = userModel.youtubeLink ?? '';

    // Initialize selected languages
    selectedLanguagesKnown = userModel.knownLanguages ?? [];
    for (int i = 0; i < languagesKnown.length; i++) {
      selectedLanguages[i].value = selectedLanguagesKnown
          .any((lang) => lang.knownLanguage == languagesKnown[i].knownLanguage);
    }

    // Initialize audio and video service types
    isVoiceSelected.value = userModel.serviceTypes
            ?.any((service) => service.serviceType == 'Voice') ??
        false;
    isVideoSelected.value = userModel.serviceTypes
            ?.any((service) => service.serviceType == 'Video') ??
        false;

    // Initialize language-specific selections
    isEnglishSelected.value = userModel.languages
            ?.any((language) => language.language == 'English') ??
        false;
    isTamilSelected.value =
        userModel.languages?.any((language) => language.language == 'Tamil') ??
            false;

    // Initialize identification files, certificates, awards, etc.
    providerIdentificationFiles = userModel.providerIdentificationFiles ?? [];

    // Initialize Identification Images (filesIdentification)
    // filesIdentification.clear();
    // if (userModel.providerIdentificationFiles != null) {
    //   for (var idFile in userModel.providerIdentificationFiles!) {
    //     if (idFile.fileUrl != null) {
    //       // Create a mock PlatformFile object based on the file URL
    //       PlatformFile platformFile = PlatformFile(
    //         name: idFile.fileUrl!.split('/').last,
    //         path: idFile.fileUrl,
    //         size: 0, // Size can be zero since we're not accessing the actual file size
    //       );
    //       filesIdentification.add(platformFile);
    //     }
    //   }
    // }

    // Initialize certificates (filesCertificate)
    certificates = userModel.certificates ?? [];
    // filesCertificate.clear();
    // if (userModel.certificates != null) {
    //   for (var certificate in userModel.certificates!) {
    //     for (var certFile in certificate.certificateFiles!) {
    //       if (certFile.fileUrl != null) {
    //         PlatformFile platformFile = PlatformFile(
    //           name: certFile.fileUrl!.split('/').last,
    //           path: certFile.fileUrl,
    //           size: 0,
    //         );
    //         filesCertificate.add(platformFile);
    //       }
    //     }
    //   }
    // }

    // Initialize awards (fileAwards)
    awards = userModel.awards ?? [];
    // fileAwards.clear();
    // if (userModel.awards != null) {
    //   for (var award in userModel.awards!) {
    //     for (var awardFile in award.awardFiles!) {
    //       if (awardFile.fileUrl != null) {
    //         PlatformFile platformFile = PlatformFile(
    //           name: awardFile.fileUrl!.split('/').last,
    //           path: awardFile.fileUrl,
    //           size: 0,
    //         );
    //         fileAwards.add(platformFile);
    //       }
    //     }
    //   }
    // }

    // Initialize other values
    // skills = userModel.skills ?? [];
    selectedIdentification = userModel.identification ?? '';
    experienceYears = int.tryParse(userModel.experienceYear ?? '0') ?? 0;
    experienceMonths = int.tryParse(userModel.experienceMonth ?? '0') ?? 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      update(['pickImage']);
      update(['textName']);
    });
  }

  void addAwardsFiles(List<PlatformFile> newFiles) {
    if (fileAwards.length + newFiles.length <= 3) {
      fileAwards.addAll(newFiles);
      update();
    }
  }

  void updateSelectedSkill(int index) {
    List<Skills> tempSkills = skills;
    tempSkills[index].isSelected = !tempSkills[index].isSelected;
    skills = tempSkills;
    update(['skillsSheet']);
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
    if (filesCertificate.isNotEmpty) fileAwards.remove(file);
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

    try {
      // Convert PlatformFile to AwardFile
      List<AwardFile> awardFiles = [];
      if (fileAwards.isNotEmpty) {
        awardFiles = fileAwards.map((platformFile) {
          return AwardFile(
            fileUrl: platformFile.path,
          );
        }).toList();
      }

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
      update(['awardsFile']);

      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Success',
          message: 'Award added successfully.',
          persistant: false,
          bgColor: Colors.green,
          snackPosition: SnackPosition.TOP,
        );
      });
    } catch (e) {
      log('Error adding award: $e');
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
      update(['fileUpload']);

      // Check for empty file paths
      if (filePaths.isEmpty ||
          filePaths.any((path) => path == null || path.isEmpty)) {
        return ResponseModel(false, "Invalid file paths provided");
      }

      // Call the uploadFile function
      Response? response = await _accountSetupRepo.uploadFile(
          containerName, filePaths, formData);

      ResponseModel responseModel;

      // Handle the response
      if (response != null &&
          response.statusCode! >= 200 &&
          response.statusCode! <= 300) {
        // Extract the file URL from the response body
        String fileUrl = response.body;
        log('File upload successful: $fileUrl');
        responseModel = ResponseModel(true, fileUrl);
      } else {
        // If the response status is an error, call the API checker and handle the error
        if (response != null) {
          ApiChecker.checkApi(response);
          responseModel = ResponseModel(
              false,
              response.body is Map
                  ? response.body["title"]?.toString() ?? "Upload failed"
                  : "Upload failed");
        } else {
          responseModel = ResponseModel(false, "No response from server");
        }
        log('File upload failed: ${responseModel.message}');
      }

      // Stop loading indicator
      isLoading = false;
      update(['fileUpload']);

      return responseModel;
    } catch (e) {
      log('File upload error: $e');
      isLoading = false;
      update(['fileUpload']);
      return ResponseModel(false, "Unexpected error during file upload: $e");
    }
  }

  Future<ResponseModel> updateAndSubmitUserAccount(BuildContext context) async {
    try {
      // Make a copy of the user model to work with
      UserModel userModelCopy = userModel;

      try {
        userModelCopy.id = StorageController().getStoredId();
      } catch (e) {
        log('Error getting stored ID: $e');
      }

      log('Starting profile update: ${jsonEncode(userModelCopy)}');

      // Start loading indicator
      isLoading = true;
      update(['terms&condition', 'saveAccountSetup']);

      // Handle profile picture upload if needed
      if (userModelCopy.profilePictureUrl != null &&
          userModelCopy.profilePictureUrl!.isNotEmpty &&
          !userModelCopy.profilePictureUrl!.startsWith('http')) {
        List<String> profilePicturePath = [userModelCopy.profilePictureUrl!];
        ResponseModel profilePictureResponse =
            await uploadFilesAndHandleResponse(
          context,
          'profilepicture',
          profilePicturePath,
          {},
        );

        if (profilePictureResponse.isSuccess) {
          userModelCopy.profilePictureUrl = profilePictureResponse.message;
          log('Profile picture uploaded successfully');
        } else {
          log('Failed to upload profile picture: ${profilePictureResponse.message}');
          return ResponseModel(false, "Failed to upload profile picture.");
        }
      }

      // Handle identification files upload
      if (userModelCopy.providerIdentificationFiles != null &&
          userModelCopy.providerIdentificationFiles!.isNotEmpty) {
        List<String> localFilePaths = [];

        for (var file in userModelCopy.providerIdentificationFiles!) {
          if (file.fileUrl != null && !file.fileUrl!.startsWith('http')) {
            localFilePaths.add(file.fileUrl!);
          }
        }

        if (localFilePaths.isNotEmpty) {
          ResponseModel identificationResponse =
              await uploadFilesAndHandleResponse(
            context,
            'identifications',
            localFilePaths,
            {},
          );

          if (identificationResponse.isSuccess) {
            List<ProviderIdentificationFile> updatedFiles = [];

            // Keep existing remote files
            for (var file in userModelCopy.providerIdentificationFiles!) {
              if (file.fileUrl != null && file.fileUrl!.startsWith('http')) {
                updatedFiles.add(file);
              }
            }

            // Add newly uploaded file
            updatedFiles.add(ProviderIdentificationFile(
                fileUrl: identificationResponse.message));

            userModelCopy.providerIdentificationFiles = updatedFiles;
            log('Identification files uploaded successfully');
          } else {
            log('Failed to upload identification files: ${identificationResponse.message}');
            return ResponseModel(
                false, "Failed to upload identification files.");
          }
        }
      }

      // Process awards
      if (userModelCopy.awards != null && userModelCopy.awards!.isNotEmpty) {
        userModelCopy.awards = await processAwards(userModelCopy.awards!);
      }

      // Process certificates
      if (userModelCopy.certificates != null &&
          userModelCopy.certificates!.isNotEmpty) {
        userModelCopy.certificates =
            await processCertificates(userModelCopy.certificates!);
      }

      // Call addAccountDetail with the updated UserModel
      ResponseModel accountResponse =
          await addAccountDetail(context, userModelCopy);

      if (accountResponse.isSuccess) {
        log('Account details updated successfully');
        Get.find<AccountSetupRepo>().saveUserData(userModelCopy);
        await Get.find<DashboardController>().getData();
        Get.find<DashboardController>().userModel =
            Get.find<AccountSetupRepo>().getUserData() ?? userModelCopy;
        Get.find<DashboardController>().youtubeThumbnailLink =
            await Get.find<DashboardController>().getYoutubeThumbnail(
                Get.find<AccountSetupRepo>().getUserData()?.youtubeLink ?? '');

        Get.find<DashboardController>().update(['dashboard']);
        return ResponseModel(true, "Account details updated successfully.");
      } else {
        log('Failed to update account details: ${accountResponse.message}');
        return ResponseModel(false,
            "Failed to update account details: ${accountResponse.message}");
      }
    } catch (e) {
      log('Unexpected error in updateAndSubmitUserAccount: $e');
      return ResponseModel(false, "Unexpected error occurred: $e");
    } finally {
      // Stop loading indicator
      isLoading = false;
      update(['terms&condition', 'saveAccountSetup']);
    }
  }

  Future<ResponseModel> addAccountDetail(
      BuildContext context, UserModel userModelIn) async {
    try {
      isLoading = true;
      update(['terms&condition']);
      update(['saveAccountSetup']);

      userModelIn.providerSkills = skills
          .where((skill) => skill.isSelected)
          .map((skill) => skill.name)
          .toList();
      final response = await _accountSetupRepo.reAddAccountDetail(userModelIn);
      ResponseModel responseModel;

      if (response.statusCode! >= 200 && response.statusCode! <= 300) {
        responseModel = ResponseModel(true, response.body.toString());
        cont.userModel = userModelIn;
      } else {
        ApiChecker.checkApi(response);
        responseModel = ResponseModel(false, response.body["title"].toString());
      }
      isLoading = false;
      update(['terms&condition']);
      update(['saveAccountSetup']);

      return responseModel;
    } catch (e) {
      //TODO : handle error if needed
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
      update(['AvailabilityDayCard']);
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

  void updateSelectedCharge(int charge) {
    selectedCharge = charge;
    txtChargesCont.text = '$charge';
    update(['chargeButtons']); // Update the buttons section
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

    try {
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
      DateTime certificateDate =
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
      log('Error adding certificate: $e');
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

  void removeCertificate(int index) {
    if (index >= 0 && index < certificates.length) {
      certificates.removeAt(index);
      update(['certificateFile']);
      // Notify listeners about changes
    } else {
      // Optionally handle the case where the index is out of range
    }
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

  Future<bool> _validateForm7(BuildContext context) async {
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
          message: 'Charges must be in limits',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 15),
        );
      });
      return false;
    }

    // Validate percentage
    // if (txtPercentage.text.isEmpty) {
    //   Get.closeCurrentSnackbar().then((value) {
    //     Snack.show(
    //       title: 'Error',
    //       message: 'Percentage cannot be empty',
    //       persistant: false,
    //       bgColor: Colors.red,
    //       snackPosition: SnackPosition.TOP,
    //       duration: const Duration(seconds: 15),
    //     );
    //   });
    //   return false;
    // }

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
          duration: const Duration(seconds: 15),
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
          duration: const Duration(seconds: 15),
        );
      });

      return false;
    }
    if (!isTamilSelected.value && !isEnglishSelected.value) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Please select atleast one language',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 15),
        );
      });

      return false;
    }
    if (!isVoiceSelected.value && !isVideoSelected.value) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Please select atleast one service',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 15),
        );
      });

      return false;
    }
    AuthRepo authRepo = Get.find();
    userModel.name = txtNameCont.text.trim();
    userModel.mobileNumber = txtPhoneCont.text.trim();
    userModel.countryCode = countryCode.value;
    userModel.email = await authRepo.readEmail();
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
          message: 'Please add your birth date first',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 15),
        );
      });

      return false;
    }
    if (experienceMonths < 0) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Experience cannot be empty',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 15),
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
          duration: const Duration(seconds: 15),
        );
      });
      return false;
    }
    // Add validation to ensure that both experienceMonths and experienceYears are not zero
    if (experienceMonths == 0 && experienceYears == 0) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Experience cannot be zero',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 15),
        );
      });

      return false;
    }
    if (txtShortBiographyCont.text.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Biography cannot be empty',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 15),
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
          duration: const Duration(seconds: 15),
        );
      });

      return false;
    }

    userModel.experienceYear = experienceYears.toString();
    userModel.experienceMonth = experienceMonths.toString();
    userModel.shortBiography = txtShortBiographyCont.text;
    userModel.address = txtAddressCont.text;

    return true;
  }

  Future<bool> _validateForm2(BuildContext context) async {
    // if (selectedIdentification.isEmpty) {
    //   showCustomSnackBar(
    //     context: context,
    //     text: AppLocalizations.of(context)!.identificationCannotBeEmpty,
    //   );
    //   return false;
    // }
    //
    // if (filesIdentification.isEmpty) {
    //   showCustomSnackBar(
    //     context: context,
    //     text: AppLocalizations.of(context)!.uploadIdCannotBeEmpty,
    //   );
    //   return false;
    // }
    //
    // // Save identification and files to user model
    // userModel.identification = selectedIdentification;
    // userModel.providerIdentificationFiles = providerIdentificationFiles;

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
          message: 'Qualification cannot be empty',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 15),
        );
      });
      return false;
    }

    // Check if no skill is selected
    if (skills.isEmpty) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Please select at least one skill',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 15),
        );
      });

      return false;
    }

    // Check if YouTube link is empty
    // if (youtubeController.text.isEmpty) {
    //   showCustomSnackBar(
    //     context: context,
    //     text: localizations.youtubeLinkCannotBeEmpty,
    //   );
    //   return false;
    // }
    // Save valid data to the user model
    userModel.qualification = qualificationController.text;
    // List tempSkills = userModel.providerSkills ?? [];

    // for (int i = 0; i < skills.length; i++) {
    //   tempSkills.add(skills[i].name);
    // }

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
          duration: const Duration(seconds: 15),
        );
      });

      return false;
    }

    userModel.knownLanguages = selectedLanguagesKnown;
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
    // debug(currentFormIndex);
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
      case 7:
        return _validateForm7(context);
      default:
        return false;
    }
  }

  void nextForm(BuildContext context) async {
    if (await validateForm(context)) {
      if (currentFormIndex == 7) {
        if (context.mounted) {
          // isLoading = true;
          // update(['terms&condition']);
          // update(['saveAccountSetup']);
          ResponseModel response = await updateAndSubmitUserAccount(context);
          // UserModel userModelCopy = UserModel.fromJson(userModel.toJson());
          // userModelCopy.awards = awards;
          // userModelCopy.certificates = certificates;
          // StorageController().saveUserInfo(userModelCopy);
          // await Future.delayed(Duration(seconds: 5));
          // log("New model : ${userModelCopy.toJson()}");
          // ResponseModel response = ResponseModel(true, 'Success');

// Check the result
          if (response.isSuccess) {
            Get.back();

            Get.delete<ProfileController>();
            Get.put(ProfileController());
            Get.closeCurrentSnackbar().then((value) {
              Snack.show(
                title: 'Success',
                message: 'Profile updated Successfully',
                persistant: false,
                bgColor: Colors.green,
                snackPosition: SnackPosition.TOP,
                duration: const Duration(seconds: 15),
              );
            });
          } else {
            log('Error saving data : ${response.message}');
            Get.closeCurrentSnackbar().then((value) {
              Snack.show(
                title: 'Error',
                message: 'Error saving your data, please try again in a moment',
                persistant: false,
                bgColor: Colors.red,
                snackPosition: SnackPosition.TOP,
                duration: const Duration(seconds: 15),
              );
            });
          }
        }
        return;
      }
      if (currentFormIndex < 7) {
        log('Previous form Index = $currentFormIndex');
        if (currentFormIndex == 0) {
          String phoneNumber = txtPhoneCont.text.trim();
          phoneNumber.replaceAll(' ', '');
          if (phoneNumber.isEmpty) {
            Get.snackbar('Error', 'Phone number cannot be empty',
                snackPosition: SnackPosition.TOP,
                duration: const Duration(seconds: 3),
                backgroundColor: Colors.red,
                colorText: Colors.white);
            return;
          }
          phoneNumber.replaceAll(' ', '');

          if (!RegExp(r'^[0-9]+$').hasMatch(phoneNumber)) {
            Get.snackbar('Error', 'Phone number should contain only digits',
                snackPosition: SnackPosition.TOP,
                duration: const Duration(seconds: 3),
                backgroundColor: Colors.red,
                colorText: Colors.white);
            return;
          }

          // Check if phone number exceeds max length of 9
          if (phoneNumber.length < 9 || phoneNumber.length > 13) {
            Get.snackbar('Error', 'Phone number not in valid range',
                snackPosition: SnackPosition.TOP,
                duration: const Duration(seconds: 3),
                backgroundColor: Colors.red,
                colorText: Colors.white);
            return;
          }
        }

        currentFormIndex++;
        pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeIn,
        );

        update(['progress']);
        log('Now form Index = $currentFormIndex');
        if (currentFormIndex == 5) {
          isAwardSection = true;
          // await Future.delayed(Duration(milliseconds: 1200));
          update(['saveAccountSetup']);
        }
        if (currentFormIndex == 6) {
          isAwardSection = false;
          isCertificateSection = true;
          // await Future.delayed(Duration(milliseconds: 1200));
          update(['saveAccountSetup']);
        }
        if (currentFormIndex == 7) {
          isCertificateSection = false;
          update(['saveAccountSetup']);
        }
      }
    }
    // debug(userModel);
  }

  // Navigate to the previous form page
  void backForm() {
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
      currentFormIndex--;

      update(['progress', 'saveAccountSetup']);
      log('Now page index : $currentFormIndex');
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

  Future<List<Award>> processAwards(List<Award> awards) async {
    List<Award> processedAwards = [];

    for (var award in awards) {
      if (award.awardFiles == null || award.awardFiles!.isEmpty) {
        // No files to process, add award as is
        processedAwards.add(award);
        continue;
      }

      List<String> filePaths = [];
      for (var file in award.awardFiles!) {
        // Only include local files that need uploading
        if (file.fileUrl != null && !file.fileUrl!.startsWith('http')) {
          filePaths.add(file.fileUrl!);
        }
      }

      if (filePaths.isEmpty) {
        // No local files to upload, add award as is
        processedAwards.add(award);
        continue;
      }

      try {
        ResponseModel fileResponse = await uploadFilesAndHandleResponse(
          Get.context!,
          'awards',
          filePaths,
          {},
        );

        if (fileResponse.isSuccess) {
          // Create new award with updated file URLs
          Award newAward = Award(
            awardName: award.awardName,
            awardDate: award.awardDate,
            awardFiles: [AwardFile(fileUrl: fileResponse.message)],
          );
          processedAwards.add(newAward);
          log('Award processed successfully: ${award.awardName}');
        } else {
          // Keep original award if upload fails
          processedAwards.add(award);
          log('Failed to process award files: ${fileResponse.message}');
        }
      } catch (e) {
        log('Error processing award: $e');
        processedAwards.add(award);
      }
    }

    return processedAwards;
  }

// Fixed method to handle certificates with proper file paths
  Future<List<Certificate>> processCertificates(
      List<Certificate> certificates) async {
    List<Certificate> processedCertificates = [];

    for (var certificate in certificates) {
      if (certificate.certificateFiles == null ||
          certificate.certificateFiles!.isEmpty) {
        // No files to process, add certificate as is
        processedCertificates.add(certificate);
        continue;
      }

      List<String> filePaths = [];
      for (var file in certificate.certificateFiles!) {
        // Only include local files that need uploading
        if (file.fileUrl != null && !file.fileUrl!.startsWith('http')) {
          filePaths.add(file.fileUrl!);
        }
      }

      if (filePaths.isEmpty) {
        // No local files to upload, add certificate as is
        processedCertificates.add(certificate);
        continue;
      }

      try {
        ResponseModel fileResponse = await uploadFilesAndHandleResponse(
          Get.context!,
          'certificates',
          filePaths,
          {},
        );

        if (fileResponse.isSuccess) {
          // Create new certificate with updated file URLs
          Certificate newCertificate = Certificate(
            certificateName: certificate.certificateName,
            certificateDate: certificate.certificateDate,
            certificateFiles: [CertificateFile(fileUrl: fileResponse.message)],
          );
          processedCertificates.add(newCertificate);
          log('Certificate processed successfully: ${certificate.certificateName}');
        } else {
          // Keep original certificate if upload fails
          processedCertificates.add(certificate);
          log('Failed to process certificate files: ${fileResponse.message}');
        }
      } catch (e) {
        log('Error processing certificate: $e');
        processedCertificates.add(certificate);
      }
    }

    return processedCertificates;
  }
}

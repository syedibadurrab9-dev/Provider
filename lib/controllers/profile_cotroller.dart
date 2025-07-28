import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:jothidam/controllers/dashboard_controller.dart';
import 'package:jothidam/data/model/user_model.dart';
import 'package:jothidam/data/respository/account_setup_repo.dart';
import 'package:jothidam/data/respository/auth_repo.dart';
import 'package:jothidam/utilities/colorconstant.dart';
import 'package:jothidam/utilities/customWidgets/customSnackbar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:jothidam/utilities/debug.dart';
import '../data/api/api_checker.dart';
import '../data/model/response/response_model.dart';

class ProfileController extends GetxController {
  // Properties
  var selectedIdentification = '';
  var filesIdentification = <PlatformFile>[].obs;
  var fileAwards = <PlatformFile>[].obs;
  var filesCertificate = <PlatformFile>[].obs;
  File? currentFile; // Current file selected
  List<Award> awards = [];
  List<Certificate> certificates = [];
  List<ProviderIdentificationFile> providerIdentificationFiles = [];
  String countryCode = '+91';
  String skills = 'Skill 1';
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
  final TextEditingController certificateNameController = TextEditingController();
  final TextEditingController certificateDateController = TextEditingController();
  final TextEditingController txtChargesCont = TextEditingController(text: "5000");
  final TextEditingController txtPercentage = TextEditingController();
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
  final PageController pageController = PageController();
  DashboardController cont = Get.find();

  XFile? imageFile;
  int selectedCharge = 5000;
  // Getters
  double get progress => (currentFormIndex) / 7;
  // User Model
  UserModel userModel = UserModel();
  @override
  void onInit() {
    super.onInit();
  }

  void initializeData() async {
    userModel = cont.userModel;

    debug(userModel);

    // Populate the form fields with values from userModel
    txtNameCont.text = userModel.name ?? '';
    txtPhoneCont.text = userModel.mobileNumber ?? '';
    txtDobCont.text = DateFormat('dd/MM/yyyy')
        .format(userModel.dateOfBirth ?? DateTime.now().subtract(const Duration(days: 6000)));
    txtShortBiographyCont.text = userModel.shortBiography ?? '';
    txtAddressCont.text = userModel.address ?? '';
    qualificationController.text = userModel.qualification ?? '';
    txtChargesCont.text = userModel.charges ?? '5000';
    txtPercentage.text = userModel.providerPercentage ?? '';
    youtubeController.text = userModel.youtubeLink ?? '';
    countryCode = userModel.countryCode ?? '+91';
    // Initialize selected languages
    selectedLanguagesKnown = userModel.knownLanguages ?? [];
    for (int i = 0; i < languagesKnown.length; i++) {
      selectedLanguages[i].value = selectedLanguagesKnown
          .any((lang) => lang.knownLanguage == languagesKnown[i].knownLanguage);
    }

    // Initialize audio and video service types
    isVoiceSelected.value =
        userModel.serviceTypes?.any((service) => service.serviceType == 'Voice') ?? false;
    isVideoSelected.value =
        userModel.serviceTypes?.any((service) => service.serviceType == 'Video') ?? false;

    // Initialize language-specific selections
    isEnglishSelected.value =
        userModel.languages?.any((language) => language.language == 'English') ?? false;
    isTamilSelected.value =
        userModel.languages?.any((language) => language.language == 'Tamil') ?? false;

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
    skills = userModel.skill ?? 'Skill 1';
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

  void removeAwardsFile(PlatformFile file) {
    fileAwards.remove(file);
    update();
  }

  void addCertificateFiles(List<PlatformFile> newFiles) {
    if (filesCertificate.length + newFiles.length <= 3) {
      filesCertificate.addAll(newFiles);
      update();
    }
  }

  void removeCertificateFile(PlatformFile file) {
    fileAwards.remove(file);
    update();
  }

  void addAwardTemporarily(BuildContext context) {
    if (awardNameController.text.isEmpty) {
      showCustomSnackBar(context: context, text: "Award name is required.");
      return;
    }

    if (awardDateController.text.isEmpty) {
      showCustomSnackBar(context: context, text: "Award date is required.");
      return;
    }

    if (fileAwards.isEmpty) {
      showCustomSnackBar(context: context, text: "You must upload at least one file.");
      return;
    }

    // Convert PlatformFile to AwardFile before adding the award
    List<AwardFile> awardFiles = fileAwards.map((platformFile) {
      return AwardFile(
        fileUrl: platformFile.path,
      );
    }).toList();

    try {
      // Parse the award date text into a DateTime object
      DateTime awardDate = DateFormat('dd/MM/yyyy').parse(awardDateController.text);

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
      fileAwards.clear();
      // Update the state/UI
      update(['awardsFile']); // Notify listeners about changes
      debug(awards);
      showCustomSnackBar(context: context, text: "Award added successfully.");
    } catch (e) {
      showCustomSnackBar(context: context, text: "Invalid date format. Please use DD/MM/YYYY.");
    }
  }

  Future<ResponseModel> uploadFilesAndHandleResponse(BuildContext context, String containerName,
      List<String> filePaths, Map<String, String> formData) async {
    try {
      // Start loading indicator
      isLoading = true;
      update(['fileUpload']); // Update the UI component responsible for file upload

      // Call the uploadFile function
      Response response = await _accountSetupRepo.uploadFile(containerName, filePaths, formData);

      ResponseModel responseModel;

      // Handle the response
      if (response.statusCode! >= 200 && response.statusCode! <= 300) {
        // Extract the file URL from the response body
        String fileUrl = response.body['resultData']; // Assuming resultData contains the URL

        responseModel = ResponseModel(true, fileUrl); // Return only the file URL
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

      // Step 1: Prepare formData if needed
      Map<String, String> formData = {
        'user_id': userModelCopy.id ?? '',
        // Any other form data needed for the file upload process
      };

      // Helper function to upload files if necessary
      Future<List<String>> processFiles(
          BuildContext context, List<String> filePaths, String uploadType) async {
        List<String> processedFileUrls = [];

        for (String filePath in filePaths) {
          if (Uri.parse(filePath).isAbsolute) {
            // It's already a URL, so we just keep it
            processedFileUrls.add(filePath);
          } else {
            // It's a local file, so we upload it
            ResponseModel response = await uploadFilesAndHandleResponse(
              context,
              uploadType,
              [filePath],
              formData,
            );

            if (response.isSuccess) {
              // Add the new URL to the list
              processedFileUrls.add(response.message);
            } else {
              throw Exception("Failed to upload $uploadType file.");
            }
          }
        }
        return processedFileUrls;
      }

      // Step 2: Handle certificate file uploads
      if (userModelCopy.certificates != null && userModelCopy.certificates!.isNotEmpty) {
        for (var certificate in userModelCopy.certificates!) {
          List<String> certificateFilePaths =
              certificate.certificateFiles!.map((file) => file.fileUrl!).toList();

          // Process certificates: only upload files that are not URLs
          List<String> processedCertificateUrls = await processFiles(
            context,
            certificateFilePaths,
            'certificates',
          );

          // Update certificate files with the processed URLs
          certificate.certificateFiles!.clear();
          certificate.certificateFiles = processedCertificateUrls
              .map((filePath) => CertificateFile(fileUrl: filePath))
              .toList();
        }
      }

      // Step 3: Handle awards file uploads
      if (userModelCopy.awards != null && userModelCopy.awards!.isNotEmpty) {
        for (var award in userModelCopy.awards!) {
          List<String> awardFilePaths = award.awardFiles!.map((file) => file.fileUrl!).toList();

          // Process awards: only upload files that are not URLs
          List<String> processedAwardUrls = await processFiles(
            context,
            awardFilePaths,
            'awards',
          );

          // Update award files with the processed URLs
          award.awardFiles!.clear();
          award.awardFiles =
              processedAwardUrls.map((filePath) => AwardFile(fileUrl: filePath)).toList();
        }
      }
      debug(userModelCopy);
      // Step 4: Call addAccountDetail with the updated UserModel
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

  Future<ResponseModel> addAccountDetail(BuildContext context, UserModel userModelIn) async {
    try {
      isLoading = true;
      update(['terms&condition']);
      update(['saveAccountSetup']);
      Response response = await _accountSetupRepo.reAddAccountDetail(userModelIn);
      ResponseModel responseModel;

      if (response.statusCode! >= 200 && response.statusCode! <= 300) {
        responseModel = ResponseModel(true, response.body.toString());
        cont.userModel = userModelIn;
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
    int index = availabilityList.indexWhere((element) => element.dayOfWeek == day);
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
    int index = availabilityList.indexWhere((element) => element.dayOfWeek == day);
    if (index != -1) {
      var availability = availabilityList[index];
      if (start.hour + 1 != end.hour || start.minute != end.minute) {
        return false;
      }
      if (end.hour < start.hour || (end.hour == start.hour && end.minute <= start.minute)) {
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
      Get.snackbar("Error", "Attempted to delete.svg an award that doesn't exist.");
    }
  }

  void addCertificateTemporarily(BuildContext context) {
    if (certificateNameController.text.isEmpty) {
      showCustomSnackBar(context: context, text: "Certificate name is required.");
      return;
    }

    if (certificateDateController.text.isEmpty) {
      showCustomSnackBar(context: context, text: "Certificate date is required.");
      return;
    }

    if (filesCertificate.isEmpty) {
      showCustomSnackBar(context: context, text: "You must upload at least one file.");
      return;
    }

    // Convert PlatformFile to CertificateFile
    List<CertificateFile> certificateFiles = filesCertificate.map((platformFile) {
      return CertificateFile(
        fileUrl: platformFile.path,
      );
    }).toList();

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
      filesCertificate.clear();

      // Update the state/UI
      update(['certificateFile']);
      showCustomSnackBar(context: context, text: "Certificate added successfully.");
    } catch (e) {
      showCustomSnackBar(context: context, text: "Invalid date format. Please use DD/MM/YYYY.");
    }
  }

  void removeCertificate(int index, BuildContext context) {
    if (index >= 0 && index < certificates.length) {
      certificates.removeAt(index);
      update(['certificateFile']);
      // Notify listeners about changes
    } else {
      // Optionally handle the case where the index is out of range
      showCustomSnackBar(
          context: context, text: "Attempted to delete.svg an award that doesn't exist.");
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
    return awards.isNotEmpty && awards.every((award) => award.awardName!.isNotEmpty);
  }

  Future<bool> _validateForm7(BuildContext context) async {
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

  // Form Validation
  Future<bool> _validateForm0(BuildContext context) async {
    if (txtNameCont.text.trim().isEmpty) {
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.nameCannotBeEmpty,
      );
      return false;
    }
    if (txtPhoneCont.text.trim().isEmpty) {
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.phoneCannotBeEmpty,
      );
      return false;
    }
    if (!isTamilSelected.value && !isEnglishSelected.value) {
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.selectAtLeastOneLanguage,
      );
      return false;
    }
    if (!isVoiceSelected.value && !isVideoSelected.value) {
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.selectAtLeastOneService,
      );
      return false;
    }
    AuthRepo _authRepo = Get.find();
    userModel.name = txtNameCont.text.trim();
    userModel.mobileNumber = txtPhoneCont.text.trim();
    userModel.countryCode = countryCode;
    userModel.email = await _authRepo.readEmail();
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
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.dateOfBirthCannotBeEmpty,
      );
      return false;
    }
    if (experienceMonths < 0) {
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.experienceCannotBeEmpty,
      );
      return false;
    }
    if (experienceYears < 0) {
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.experienceCannotBeEmpty,
      );
      return false;
    }
    // Add validation to ensure that both experienceMonths and experienceYears are not zero
    if (experienceMonths == 0 && experienceYears == 0) {
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.experienceCannotBeZero,
      );
      return false;
    }
    if (txtShortBiographyCont.text.isEmpty) {
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.shortBiographyCannotBeEmpty,
      );
      return false;
    }
    if (txtAddressCont.text.isEmpty) {
      showCustomSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.addressCannotBeEmpty,
      );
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
    final localizations = AppLocalizations.of(context)!;

    // Check if qualification is empty
    if (qualificationController.text.isEmpty) {
      showCustomSnackBar(
        context: context,
        text: localizations.qualificationCannotBeEmpty,
      );
      return false;
    }

    // Check if no skill is selected
    if (skills.isEmpty) {
      showCustomSnackBar(
        context: context,
        text: localizations.skillsCannotBeEmpty,
      );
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
    userModel.skill = skills;
    userModel.youtubeLink = youtubeController.text;

    return true;
  }

  Future<bool> _validateForm4(BuildContext context) async {
    if (!isLanguagesValid()) {
      showCustomSnackBar(
        context: context,
        text: 'Please select at least one language.',
      );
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
    debug(currentFormIndex);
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
          ResponseModel response = await updateAndSubmitUserAccount(context);

// Check the result
          if (response.isSuccess) {
            context.pop();
            Get.delete<ProfileController>();
            showCustomSnackBar(
                context: context,
                text: "Data updated Successfully",
                backgroundColor: AppColors.kGreen);
          } else {
            print('Failed to update account: ${response.message}');
          }
        }
        return;
      }
      if (currentFormIndex < 7) {
        currentFormIndex++;
        pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeIn,
        );
        update(['progress']);
      }
    }
    debug(userModel);
  }

  // Navigate to the previous form page
  void backForm() {
    if (currentFormIndex > 0) {
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
    update(['progress']);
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
